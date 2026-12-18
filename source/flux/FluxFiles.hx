package flux;

using StringTools;

/**
 * Flux: leer archivos igual en Flux Engine y en Flux Slice Engine.
 *
 * En Flux Slice (P-Slice) los archivos pasan por NativeFileSystem, que también encuentra
 * los que vienen adentro del APK en Android; en Flux Engine, por sys.FileSystem. El código
 * de Flux que se comparte entre los dos engines (los scripts, por ejemplo) usa esta clase.
 */
class FluxFiles
{
	public static inline function exists(path:String):Bool
	{
		#if FLUX_SLICE
		return path != null && NativeFileSystem.exists(path);
		#elseif sys
		return path != null && sys.FileSystem.exists(path);
		#else
		return false;
		#end
	}

	public static inline function isDirectory(path:String):Bool
	{
		#if FLUX_SLICE
		return path != null && NativeFileSystem.isDirectory(path);
		#elseif sys
		return path != null && sys.FileSystem.exists(path) && sys.FileSystem.isDirectory(path);
		#else
		return false;
		#end
	}

	/** El texto del archivo, o null si no se puede leer. */
	public static function getContent(path:String):Null<String>
	{
		if (path == null)
			return null;
		#if FLUX_SLICE
		return NativeFileSystem.getContent(path);
		#elseif sys
		return sys.FileSystem.exists(path) ? sys.io.File.getContent(path) : null;
		#else
		return null;
		#end
	}

	/** Los bytes del archivo, o null si no se puede leer (para los textos que no son UTF-8). */
	public static function getBytes(path:String):Null<haxe.io.Bytes>
	{
		if (path == null)
			return null;
		#if FLUX_SLICE
		// igual que NativeFileSystem.getContent: los mods en el disco y lo demás en los assets del juego
		var isModded:Bool = path.startsWith('mods');
		#if OPENFL_LOOKUP
		if (!isModded)
			return openfl.utils.Assets.exists(path) ? openfl.utils.Assets.getBytes(path) : null;
		#end
		#if NATIVE_LOOKUP
		var real:Null<String> = NativeFileSystem.getPathLike(path);
		return (real != null && !sys.FileSystem.isDirectory(real)) ? sys.io.File.getBytes(real) : null;
		#else
		return null;
		#end
		#elseif sys
		return (sys.FileSystem.exists(path) && !sys.FileSystem.isDirectory(path)) ? sys.io.File.getBytes(path) : null;
		#else
		return null;
		#end
	}

	/** Lo que hay en la carpeta (sin la ruta), o una lista vacía. */
	public static function readDirectory(path:String):Array<String>
	{
		if (!isDirectory(path))
			return [];
		#if FLUX_SLICE
		var list:Array<String> = NativeFileSystem.readDirectory(path);
		#else
		var list:Array<String> = sys.FileSystem.readDirectory(path);
		#end
		return list != null ? list : [];
	}
}
