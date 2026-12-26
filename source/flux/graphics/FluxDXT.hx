package flux.graphics;

import haxe.io.Bytes;
import openfl.display.BitmapData;
import openfl.display3D.Context3D;
import openfl.display3D.textures.TextureBase;
import openfl.geom.Rectangle;

/**
 * Flux Slice: las texturas .astc (las comprimidas para celulares) en una PC, sin perder el ahorro de memoria.
 *
 * En un celular, P-Slice carga los .astc tal cual. Las placas de video de PC no leen ASTC, y decodificado un .astc
 * ocupa lo mismo que un .png: 4 bytes por punto.
 * FluxDXT lo pasa a DXT5 mientras carga (o a DXT1 si no tiene transparencia): lo leen todas las placas de PC, y
 * ocupa 4 veces menos en la memoria (8 el DXT1). El trabajo lo hace C++ en varios hilos (flux_dxt.cpp, en
 * source/flux/vendor/texture2ddecoder).
 *
 * La imagen queda solo en la memoria de video, como con "GPU Caching": los scripts no le pueden leer los puntos.
 * En un celular, con los .astc, tampoco se puede.
 */
#if (cpp && desktop && ATSC_SUPPORT)
@:build(flux.graphics.FluxDXTBuild.inject())
@:cppFileCode('
#include "flux_dxt.h"
#include "flux_textures.h"

// Mientras trabajan no tocan objetos de Haxe: leen y escriben los bytes de los dos arrays, que la función de Haxe
// que llama sigue teniendo. Así no congelan al resto del juego si se usan en un hilo de la pantalla de carga.
static int fluxAstcToDXT(::Array< unsigned char > file, int width, int height, int blockX, int blockY, ::Array< unsigned char > out)
{
	const unsigned char *blocks = (const unsigned char *)file->getBase() + 16;
	unsigned char *target = (unsigned char *)out->getBase();
	hx::EnterGCFreeZone();
	int made = flux_texture_to_dxt(20, blocks, width, height, blockX, blockY, target, true);
	hx::ExitGCFreeZone();
	return made;
}

static bool fluxAstcToPixels(::Array< unsigned char > file, int width, int height, int blockX, int blockY, ::Array< unsigned char > out)
{
	const unsigned char *blocks = (const unsigned char *)file->getBase() + 16;
	unsigned char *target = (unsigned char *)out->getBase();
	hx::EnterGCFreeZone();
	bool made = flux_texture_decode(20, blocks, width, height, blockX, blockY, target);
	hx::ExitGCFreeZone();
	return made;
}
')
#end
@:access(openfl.display3D.Context3D)
class FluxDXT
{
	/** Si esta versión de Flux puede pasar los .astc a DXT (las de PC). */
	public static inline final SUPPORTED:Bool = #if (cpp && desktop && ATSC_SUPPORT) true #else false #end;

	/** Si la placa de video lee DXT (null: todavía no se sabe). */
	static var reads:Null<Bool> = null;

	/** Si la placa de video lee los .astc tal cual (null: todavía no se sabe). */
	static var readsDirectly:Null<Bool> = null;

	/**
	 * Si los .astc sirven en este aparato: tal cual en un celular, o pasados a DXT en una PC. Se le pregunta a la placa
	 * de video una sola vez, y tiene que ser desde el hilo principal: por eso Main llama a esto al abrir el juego,
	 * antes de que haya pantallas de carga.
	 */
	public static function readsAstc():Bool
	{
		if (available())
			return true;
		#if ATSC_SUPPORT
		if (readsDirectly == null && context() != null)
			readsDirectly = backend.Native.isASTCSupported();
		#end
		return readsDirectly == true;
	}

	/**
	 * Si para esta imagen hay que buscar su .astc. En un celular siempre, como en P-Slice; en una PC, solo si no está
	 * el .png.
	 */
	public static function wantsAstc(png:String):Bool
		return readsAstc() && (!available() || !NativeFileSystem.exists(png));

	/** Si acá los .astc se pasan a DXT: en una PC con una placa de video que lo lee, que son todas. */
	public static function available():Bool
	{
		if (reads != null)
			return reads;
		if (!SUPPORTED)
			return false;
		final context:Null<Context3D> = context();
		if (context == null)
			return false;
		final extensions:Null<Array<String>> = context.gl.getSupportedExtensions();
		return reads = extensions != null && extensions.contains('EXT_texture_compression_s3tc');
	}

	/**
	 * Un .astc listo para dibujar, o null si no se pudo leer. Sirve desde cualquier hilo: la textura se crea después,
	 * en el hilo principal (ver FluxDXTBitmap). Con `pixels` se decodifica como un .png, para poder leerle los puntos.
	 */
	public static function fromAstc(bytes:Null<Bytes>, pixels:Bool = false):Null<BitmapData>
	{
		if (!available() || bytes == null || bytes.length < 32 || bytes.getInt32(0) != 0x5CA1AB13)
			return null;
		final blockX:Int = bytes.get(4);
		final blockY:Int = bytes.get(5);
		final width:Int = bytes.getUInt16(7) | (bytes.get(9) << 16);
		final height:Int = bytes.getUInt16(10) | (bytes.get(12) << 16);
		if (blockX < 4 || blockX > 12 || blockY < 4 || blockY > 12 || bytes.get(6) != 1) // los de 3D no sirven
			return null;
		if (width < 1 || height < 1 || width > 16384 || height > 16384)
			return null;
		if (bytes.length < 16 + Math.ceil(width / blockX) * Math.ceil(height / blockY) * 16) // está cortado
			return null;

		if (pixels)
		{
			final image:Bytes = Bytes.alloc(width * height * 4);
			if (!decode(bytes, width, height, blockX, blockY, image))
				return null;
			final buffer = new lime.graphics.ImageBuffer(lime.utils.UInt8Array.fromBytes(image), width, height);
			return BitmapData.fromImage(new lime.graphics.Image(buffer, 0, 0, width, height));
		}

		final blocks:Int = ((width + 3) >> 2) * ((height + 3) >> 2);
		final out:Bytes = Bytes.alloc(blocks * 16);
		return switch (convert(bytes, width, height, blockX, blockY, out))
		{
			case 5: new FluxDXTBitmap(width, height, true, out);
			case 1: new FluxDXTBitmap(width, height, false, out.sub(0, blocks * 8));
			default: null;
		}
	}

	/** Sube ya una imagen de `fromAstc` a la memoria de video, para que no sea la primera vez que se dibuja. */
	public static function upload(bitmap:Null<BitmapData>):Void
	{
		final context:Null<Context3D> = Std.isOfType(bitmap, FluxDXTBitmap) ? context() : null;
		if (context != null)
			bitmap.getTexture(context);
	}

	static function context():Null<Context3D>
	{
		final stage = openfl.Lib.current != null ? openfl.Lib.current.stage : null;
		return stage != null ? stage.context3D : null;
	}

	/** Devuelve 5 si quedó en DXT5, 1 si quedó en DXT1 (en la primera mitad de `out`) o 0 si no se pudo. */
	static function convert(bytes:Bytes, width:Int, height:Int, blockX:Int, blockY:Int, out:Bytes):Int
	{
		#if (cpp && desktop && ATSC_SUPPORT)
		return untyped __cpp__('fluxAstcToDXT({0}, {1}, {2}, {3}, {4}, {5})', bytes.getData(), width, height, blockX, blockY, out.getData());
		#else
		return 0;
		#end
	}

	static function decode(bytes:Bytes, width:Int, height:Int, blockX:Int, blockY:Int, out:Bytes):Bool
	{
		#if (cpp && desktop && ATSC_SUPPORT)
		return untyped __cpp__('fluxAstcToPixels({0}, {1}, {2}, {3}, {4}, {5})', bytes.getData(), width, height, blockX, blockY, out.getData());
		#else
		return false;
		#end
	}
}

/** Una imagen en DXT. Se sube a la memoria de video cuando la piden para dibujar, y ahí se suelta la copia de la RAM. */
@:access(openfl.display3D.Context3D)
class FluxDXTBitmap extends BitmapData
{
	var blocks:Null<Bytes>;
	var alpha:Bool;

	public function new(width:Int, height:Int, alpha:Bool, blocks:Bytes)
	{
		super(0, 0, true, 0); // con el tamaño en 0 no reserva los puntos
		this.width = __textureWidth = width;
		this.height = __textureHeight = height;
		this.alpha = alpha;
		this.blocks = blocks;
		rect = new Rectangle(0, 0, width, height);
		readable = false;
		__isValid = true;
	}

	override public function getTexture(context:Context3D):TextureBase
	{
		if (blocks != null && __isValid)
		{
			__texture = new FluxDXTTexture(context, width, height, alpha, blocks);
			__textureContext = context.__context;
			blocks = null;
		}
		return super.getTexture(context);
	}

	override public function dispose():Void
	{
		blocks = null;
		super.dispose();
	}
}

@:access(openfl.display3D.Context3D)
private class FluxDXTTexture extends TextureBase
{
	static inline final DXT1:Int = 0x83F0;
	static inline final DXT5:Int = 0x83F3;

	public function new(context:Context3D, width:Int, height:Int, alpha:Bool, blocks:Bytes)
	{
		super(context);
		final gl = context.gl;
		__textureTarget = gl.TEXTURE_2D;
		__width = width;
		__height = height;
		__format = __internalFormat = alpha ? DXT5 : DXT1;
		context.__bindGLTexture2D(__textureID);
		gl.compressedTexImage2D(__textureTarget, 0, __internalFormat, width, height, 0, lime.utils.UInt8Array.fromBytes(blocks));
		context.__bindGLTexture2D(null);
	}
}
