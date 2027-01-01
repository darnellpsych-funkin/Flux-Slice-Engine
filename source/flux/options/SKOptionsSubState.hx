package flux.options;

import options.BaseOptionsMenu;
import options.Option;

/**
 * Flux Slice: SK Options (Opciones > SK Options), las opciones propias de SK Slice Engine: los splashes, y lo que hace falta
 * para que corra bien en computadoras y teléfonos lentos.
 *
 * Las de optimización vienen de SKEngine, que las tomó de JS Engine de JordanSantiago
 * (https://github.com/JordanSantiagoYT/FNF-JS-Engine, licencia Apache 2.0), con los mismos nombres de variable.
 *
 * Para sumar una, agrégala acá y pon su variable en `SaveVariables` (backend/ClientPrefs.hx).
 */
class SKOptionsSubState extends BaseOptionsMenu
{
	public function new()
	{
		title = 'SK Options';
		rpcTitle = 'SK Options'; // Discord Rich Presence

		addBool('Splashes de notas', 'El destello de las flechas al pegar una nota muy bien.\nSu transparencia se cambia en Visuals.', 'noteSplashes');
		addBool('Splashes de holds', 'El brillo de las flechas mientras mantienes una nota larga.\nSu transparencia se cambia en Visuals.', 'holdSplashes');

		addBool('Personajes y escenario', 'Si lo apagas, en las canciones solo se ve el HUD: no se dibujan los personajes ni el escenario.\nEs lo que más ayuda si el juego va lento.', 'charsAndBG');
		addBool('Mostrar calificaciones', 'Los Sick!!, Good, Bad y Shit al pegar una nota.', 'ratingPopups');
		addBool('Mostrar números de combo', 'Los números del combo al pegar una nota.', 'comboPopups');
		addBool('Luz en las flechas del oponente', 'Si lo apagas, las flechas del oponente no se iluminan cuando canta.', 'opponentLightStrum');
		addBool('Luz en tus flechas', 'Si lo apagas, tus flechas no se iluminan al pegar una nota.', 'playerLightStrum');
		addBool('Luz en las flechas con botplay', 'Si lo apagas, con botplay tus flechas no se iluminan.', 'botLightStrum');

		var option:Option = new Option('Máximo de notas en pantalla',
			'Cuántas notas puede haber a la vez en la pantalla (0 = sin límite).\nSirve para los charts con miles de notas: las que sobran aparecen cuando hay lugar.',
			'maxNotes', INT);
		option.displayFormat = '%v';
		option.minValue = 0;
		option.maxValue = 10000;
		option.changeValue = 50;
		option.scrollSpeed = 1000;
		addOption(option);
		addBool('Menos lag con botplay', 'Con botplay no salen las calificaciones, el combo ni los splashes de las notas.\nEl puntaje se cuenta igual.', 'lessBotLag');

		addBool('Sin onSpawnNote en los scripts', 'Los scripts no reciben onSpawnNote cuando aparece cada nota.\nDéjalo apagado si un mod lo usa.', 'noSpawnFunc');
		addBool('Sin eventos de notas en los scripts', 'Los scripts no reciben goodNoteHit ni opponentNoteHit (ni los Pre).\nMuchos mods los usan para sus mecánicas.', 'noHitFuncs');
		addBool('Recolector de basura en canciones', 'Si lo apagas, el juego no libera memoria durante la canción: evita tirones, pero usa más RAM.\nAl salir de la canción vuelve a prenderse.', 'enableGC');

		super();
	}

	function addBool(name:String, description:String, variable:String):Option
		return addOption(new Option(name, description, variable, BOOL));
}
