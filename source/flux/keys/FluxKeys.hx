package flux.keys;

/**
 * Flux Slice: lo mínimo de Multi-Keys que usan los módulos de V-Slice mientras Multi-Keys
 * (source/flux/keys de Flux Engine) no esté en Flux Slice: siempre 4 teclas.
 * Cuando llegue Multi-Keys, este archivo se reemplaza por el de Flux.
 */
class FluxKeys
{
	/** Dirección 0-3 de un carril, para lo que solo entiende 4 direcciones (en 4 teclas, `lane % 4`). */
	public static inline function dir4(lane:Int):Int
		return lane < 0 ? 0 : lane % 4;
}
