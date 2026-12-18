package flux.luaslice;

#if FLUX_LUASLICE
import flixel.FlxState;
import states.PlayState;

/**
 * Los scripts de LuaSlice de los menús, uno por pantalla (como en LuaSlice):
 *
 *  - `<Clase>.luag` (MainMenuState.luag, FreeplayState.luag, TitleState.luag...): onCreate.
 *  - `scripts/menu` en el menú principal (onCreate), `scripts/freeplay` (onFreeplayCreate,
 *    onFreeplayUpdate, onFreeplayClose) y `scripts/story` (onStoryCreate, onStoryUpdate,
 *    onStoryClose). `scripts/options` lo carga FluxLuaSliceOptions al abrir las opciones.
 *
 * Todos reciben onUpdate(elapsed), onBeatHit(beat), onStepHit(step) y onDestroy, y los
 * eventos de V-Slice de su pantalla.
 */
class FluxLuaSliceStates
{
	public static var managers(default, null):Array<FluxLuaSlice> = [];

	static var initialized:Bool = false;

	public static function init():Void
	{
		if (initialized)
			return;
		initialized = true;
		FlxG.signals.preStateSwitch.add(onPreStateSwitch);
		FlxG.signals.postStateSwitch.add(onPostStateSwitch);
		FlxG.signals.postUpdate.add(onPostUpdate);
	}

	static function onPreStateSwitch():Void
	{
		for (manager in managers.copy())
		{
			switch (manager.kind)
			{
				case 'freeplay':
					manager.callHook('onFreeplayClose');
				case 'story':
					manager.callHook('onStoryClose');
				default:
			}
			manager.destroy();
		}
		managers = [];
		#if FLUX_SLICE
		freeplayManager = null;
		freeplaySub = null;
		#end
	}

	static function onPostStateSwitch():Void
	{
		var state:FlxState = FlxG.state;
		if (state == null || Std.isOfType(state, PlayState) || FluxLuaSliceMods.list().length == 0)
			return;
		#if FLUX_SLICE
		// el states.FreeplayState de P-Slice solo abre MainMenuState con el freeplay (un substate, ver subStateUpdate)
		if (Std.isOfType(state, states.FreeplayState))
			return;
		#end
		var name:String = Type.getClassName(Type.getClass(state)).split('.').pop();
		start(state, 'state', FluxLuaSliceMods.classScripts(name), 'onCreate');
		switch (name)
		{
			case 'MainMenuState':
				start(state, 'menu', FluxLuaSliceMods.stateScripts('menu'), 'onCreate');
			case 'FreeplayState':
				start(state, 'freeplay', FluxLuaSliceMods.stateScripts('freeplay'), 'onFreeplayCreate');
			case 'StoryMenuState':
				start(state, 'story', FluxLuaSliceMods.stateScripts('story'), 'onStoryCreate');
			default:
		}
	}

	/** Carga los scripts para esa pantalla y llama a su función de inicio (null si no hay scripts). */
	public static function start(state:FlxState, kind:String, files:Array<FluxLuaSliceMods.LuaSliceFile>, createHook:String):FluxLuaSlice
	{
		if (state == null || files == null || files.length == 0)
			return null;
		var manager:FluxLuaSlice = new FluxLuaSlice(state, kind);
		for (file in files)
			manager.load(file.path, file.mod);
		managers.push(manager);
		manager.callHook(createHook);
		return manager;
	}

	static function onPostUpdate():Void
	{
		if (managers.length == 0)
			return;
		var elapsed:Float = FlxG.elapsed;
		for (manager in managers.copy())
		{
			if (manager.destroyed || manager.owner != FlxG.state)
				continue;
			manager.callHook('onUpdate', [elapsed]);
			switch (manager.kind)
			{
				case 'freeplay':
					manager.callHook('onFreeplayUpdate', [elapsed]);
				case 'story':
					manager.callHook('onStoryUpdate', [elapsed]);
				default:
			}
		}
	}

	#if FLUX_SLICE
	// ----- Flux Slice: el freeplay de P-Slice es un substate (mikolka.vslice.freeplay.FreeplayState) -----

	static var freeplayManager:FluxLuaSlice = null;
	static var freeplaySub:FlxState = null;

	/** Lo llama MusicBeatSubstate en cada update: el freeplay de P-Slice arranca los scripts de scripts/freeplay. */
	public static function subStateUpdate(sub:FlxState, elapsed:Float):Void
	{
		if (!Std.isOfType(sub, mikolka.vslice.freeplay.FreeplayState))
			return;
		if (freeplaySub != sub)
		{
			freeplaySub = sub;
			freeplayManager = null;
			if (FluxLuaSliceMods.list().length > 0)
			{
				start(sub, 'state', FluxLuaSliceMods.classScripts('FreeplayState'), 'onCreate');
				freeplayManager = start(sub, 'freeplay', FluxLuaSliceMods.stateScripts('freeplay'), 'onFreeplayCreate');
			}
		}
		// los de este substate (no son de FlxG.state, así que onPostUpdate no los llama)
		for (manager in managers.copy())
			if (!manager.destroyed && manager.owner == sub)
			{
				manager.callHook('onUpdate', [elapsed]);
				if (manager.kind == 'freeplay')
					manager.callHook('onFreeplayUpdate', [elapsed]);
			}
	}

	/** Lo llama MusicBeatSubstate al destruirse: se cierran los scripts del freeplay. */
	public static function subStateDestroy(sub:FlxState):Void
	{
		if (sub == null || sub != freeplaySub)
			return;
		for (manager in managers.copy())
			if (manager.owner == sub)
			{
				if (!manager.destroyed)
				{
					if (manager.kind == 'freeplay')
						manager.callHook('onFreeplayClose');
					manager.destroy();
				}
				managers.remove(manager);
			}
		freeplayManager = null;
		freeplaySub = null;
	}
	#end

	/** Lo llama MusicBeatState.beatHit. */
	public static function beatHit(state:FlxState, beat:Int):Void
	{
		for (manager in managers.copy())
			if (!manager.destroyed && manager.owner == state)
				manager.callHook('onBeatHit', [beat]);
	}

	/** Lo llama MusicBeatState.stepHit. */
	public static function stepHit(state:FlxState, step:Int):Void
	{
		for (manager in managers.copy())
			if (!manager.destroyed && manager.owner == state)
				manager.callHook('onStepHit', [step]);
	}
}
#end
