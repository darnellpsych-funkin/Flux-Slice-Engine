<!-- Thanks soushimiya for this README template! -->
<!-- Improved compatibility of back to top link: See: https://github.com/othneildrew/Best-README-Template/pull/73 -->
<a id="readme-top"></a>

# SK Slice Engine

Antes se llamaba **Flux Slice Engine**. Es el mismo engine: los mods, los `.flux` y todo lo demás siguen igual. En Android se instala como una app nueva, aparte de la vieja: copia tus mods antes de desinstalarla.

Fork de [P-Slice Engine](https://github.com/Psych-Slice/P-Slice) (el cruce de Psych Engine y V-Slice de mikolka9144) con lo de [SKEngine](https://github.com/darnellpsych-funkin/FNF-SKEngine). P-Slice sigue igual; lo que suma SKEngine está en `source/flux` y los cambios en el código de P-Slice están marcados con `// Flux Slice:`, el nombre de antes. Más abajo está el README original de P-Slice.

## SK Options

*Opciones > SK Options* junta las opciones propias de este engine. Todas empiezan como en P-Slice.

- **Splashes de notas** y **Splashes de holds**: el destello al pegar una nota muy bien y el brillo de las notas largas, cada uno por separado. (Su transparencia se cambia en *Visuals*.)
- **Para computadoras y teléfonos lentos:** sin personajes ni escenario (es la que más ayuda), sin calificaciones, sin números de combo, sin la luz de las flechas, un máximo de notas en pantalla, menos lag con botplay, sin avisar de cada nota a los scripts y sin el recolector de basura en las canciones. Son las de [SKEngine](https://github.com/darnellpsych-funkin/FNF-SKEngine), que las tomó de [JS Engine](https://github.com/JordanSantiagoYT/FNF-JS-Engine) (Apache 2.0).

Además, los personajes que se cargan antes de tiempo (`alpha = 0.00001`) se dibujan una sola vez, no en todos los cuadros.

## FluxScript

[FluxScript](https://github.com/darnellpsych-funkin/FluxScript) es el addon de HScript de SKEngine (viene incluido en `source/flux/vendor/fluxscript`, no hay que instalar nada). Se escribe como un `.hx` de Psych y además tiene:

- las clases sin `import` y los campos del juego directo (`health = 2`, `camGame.zoom`),
- textos con variables (`'Hola $nombre'`), `on('beatHit', función)`, `wait`/`every` y `task.wait`,
- la API de Lua de Psych (`makeLuaSprite`, `doTweenX`, `runTimer`...),
- `.fluxx` (FluxScript X): además clases dentro del script, propiedades, `static`, `is`, `cast`...

Los `.flux` y `.fluxx` van en las mismas carpetas que los `.hx`: `scripts/`, `data/<canción>/`, `stages/`, `characters/`, `custom_events/` y `custom_notetypes/` (los notetypes hechos con scripts de SKEngine también salen en el editor de charts). Como en SKEngine, `.hscript` es lo mismo que `.hx`. También:

- **Globales** (corren en todos los menús y canciones): `.fluxg` y `.fluxgx` en `scripts/`, o cualquier `.flux` en `scripts/global/`.
- **De un menú**: `states/<Menú>.flux`, por ejemplo `mods/MiMod/states/MainMenuState.flux`. Los menús de P-Slice se llaman `TitleState`, `MainMenuState`, `StoryMenuState`, `OptionsState`...
- **De un substate**: también `states/<Substate>.flux`, como `states/FreeplayState.flux` (en P-Slice el freeplay es un substate encima de `MainMenuState`), `states/PauseSubState.flux` o `states/GameOverSubstate.flux`. Se cargan cuando se abre el substate, y ahí `game`, `add()` y `getProperty` son del substate. Reciben `onCreate`, `onCreatePost`, `onUpdate`, `onUpdatePost`, `onStepHit`, `onBeatHit` y `onDestroy`.
- **Desde Lua**: `runFluxScript(código, ?función, ?argumentos)`, `runFluxScriptX(...)`, `addFluxScript('scripts/algo.flux')`, `callFluxScript`, `runFluxFunction('fluxscript', función, argumentos)`... y las palancas del control (`getStick`, `getStickStrength`, `getStickAngle`, `getTrigger`).

```haxe
// mods/MiMod/scripts/hola.flux
function onCreatePost() {
    var texto = new FlxText(0, 20, FlxG.width, 'Hola desde FluxScript en $songName', 24);
    texto.alignment = 'center';
    texto.cameras = [camHUD];
    add(texto);
}

on('beatHit', function(beat) {
    if (beat % 4 == 0) camGame.zoom += 0.03;
});
```

## LuaJ

[LuaJ](https://github.com/darnellpsych-funkin/luaj) es el Lua de SKEngine (viene incluido en `source/flux/vendor/luaj` y se compila con el juego, en PC y en el celular). Un `.lua` de Psych funciona igual con la extensión `.luaj`, y además tiene una sintaxis más corta, esperas y los objetos del juego directo:

```lua
-- mods/MiMod/data/mi-cancion/luces.luaj
function onSongStart()
	hastaBeat(16)                              -- espera sin timers
	FlxTween.tween(bf, {alpha: 0.5}, 1, {onComplete: t -> bf.alpha = 1})
	esperar(2)
	camGame.zoom += 0.1
end

function onBeatHit()
	if curBeat % 4 != 0 then return end
	debugPrint(`Beat {curBeat}, vida {health * 50, 0}%`)
end
```

- `.luaj` es el normal, `.luajx` además tiene clases (`class Jefe extends FlxSprite`), `switch` y `try`/`catch`, y `.luajxx` los modcharts y los charts listos para usar.
- Van donde van los `.lua` (también con `addLuaScript('scripts/algo.luaj')`), en los menús y substates (`states/MainMenuState.luaj`, `states/FreeplayState.luaj`) y como globales: `.luajg` y `.luajgx` en `scripts/`.
- `require('utiles')` carga `.luajx`, `.luaj`, `.lua`, `.luau`, `.luauc`, `.tss` y los demás lenguajes de SKEngine.
- Los errores salen en pantalla con la línea y en español: `la función 'setPropery' no existe (¿quisiste decir 'setProperty'?)`.

Todo el lenguaje está explicado en [su README](https://github.com/darnellpsych-funkin/luaj#readme), con ejemplos.

## GDScript

Los `.gd` son scripts en GDScript, el lenguaje de [Godot Engine](https://godotengine.org), con un intérprete propio hecho en Haxe que sigue Godot 4 (`source/flux/langs/gdscript`; funciona en PC y en el celular). No corre juegos ni escenas de Godot (`.tscn`): son scripts para FNF, con los objetos del juego y las funciones de Psych directo.

```gdscript
# mods/MiMod/data/mi-cancion/cartel.gd
extends Node

@onready var cartel := Label.new()

func _ready():
	cartel.text = "¡Hola!"
	cartel.position = Vector2(400, 200)
	add_child(cartel)
	await until_beat(16)
	create_tween().tween_property(cartel, "position:y", 500, 1.0)

func _on_beat_hit(beat):
	boyfriend.scale = Vector2(1.1, 1.1) if beat % 2 == 0 else Vector2.ONE
```

- `_ready()`, `_process(delta)`, `_input(event)` y los eventos del juego (`_on_beat_hit`, `good_note_hit`...), que también son señales: `beat_hit.connect(...)`, `await song_start`.
- Nodos hechos con los de Flixel: `Sprite2D`, `AnimatedSprite2D`, `Label`, `ColorRect`, `Node2D`, `CanvasLayer`, `Timer`, `AudioStreamPlayer`, y `create_tween()`. `position`, `modulate`, `flip_h`, `add_child`... funcionan en cualquier objeto del juego.
- Un archivo con `class_name` es una clase para los otros `.gd` del mod. También van en los menús (`states/FreeplayState.gd`) y como globales (`scripts/reloj.gdg`).

Todo está explicado en el [README de SKEngine](https://github.com/darnellpsych-funkin/FNF-SKEngine#gdscript-gd), con ejemplos.

## Otros lenguajes

SK Slice también trae los otros lenguajes de SKEngine: los HScript de otros engines (incluidos en `source/flux/vendor`), los que SKEngine hizo de cero en Haxe (en `source/flux/langs`) y dos que vienen en librerías, NXScript y RuleScript (el setup las instala). Van en las mismas carpetas que los `.flux` (canciones, escenarios, personajes, eventos, notetypes, `states/` y los globales) y tienen el preset de los `.hxs` de SKEngine:

| Lenguaje | Extensión | De dónde viene |
|---|---|---|
| NXScript | `.nx`, `.nxs` | [nxscript 0.5.8](https://github.com/senioritaelizabeth/NxScript) (librería; solo en PC) |
| RuleScript | `.rhx` | [rulescript 0.2.0](https://github.com/Kriptel/RuleScript) + hscript 2.6.0 (librerías; solo en PC) |
| HScript expandido | `.hxs` | [hscript-improved](https://github.com/CodenameCrew/hscript-improved) de Codename Engine (`source/flux/vendor/hsimproved`) |
| hscript-plus | `.hsp` | [hscript-plus](https://github.com/DleanJeans/hscript-plus) de Dlean Jeans (`source/flux/vendor/hsplus`) |
| SScript | `.ss` | [SScript 24.0.0](https://github.com/ThomasDarkson/SScript) (`source/flux/vendor/sscript`) |
| Luau | `.luau` | [Luau](https://github.com/luau-lang/luau), el Lua de Roblox (`source/flux/vendor/luau`, se compila con el juego; solo en PC) |
| Luau clásico | `.luauc` | Los `.lua` de Psych (`getProperty`, `makeLuaSprite`...) corriendo en Luau (solo en PC) |
| Visual Script | `.vscript` | Nodos que se conectan en un editor dentro del juego (en PC: menú de editores > Visual Script Editor), basado en [VisualScriptEngine](https://github.com/kovacsv/VisualScriptEngine) de Viktor Kovacs (`source/flux/visualscript`) |
| ZS Script | `.zs` | El transpilador de ZS a Lua de [ZS Engine](https://github.com/SuperHero2010/FNF-ZSEngine) (`source/flux/vendor/zsscript`): se corre como un `.lua` |
| TScript | `.tscript` | [TScript](https://github.com/TGlas/tscript) de Tobias Glasmachers |
| TScript clásico | `.tss` | El TScript tipo C de Kevery (2004, [tscripta.sourceforge.net](http://tscripta.sourceforge.net)) |
| FScript | `.fss` | [FScript](https://github.com/FScriptLang/FScript) de Magnus Opera, tipo F#/ML |
| EScript | `.escript` | [EScript](https://github.com/EScript/EScript) de Claudius Jähn |
| MScript | `.mscript` | [mscript](https://github.com/chrisrink10/mscript) de Chris Rink |
| GDScript | `.gd` | El lenguaje de [Godot Engine](https://godotengine.org), hecho en Haxe: señales, `await` y nodos (ver la sección de abajo) |

Si falla una función que el juego llama solo (el `onComplete` de un `FlxTween`, un `FlxTimer`, una señal...), el error se avisa en pantalla con el archivo y la línea, y el juego sigue: también en los `.hx` y en los `.hxc` de V-Slice. Los lenguajes de `source/flux/langs` reciben además el número en `onStepHit(step)`, `onBeatHit(beat)` y `onSectionHit(sección)`.

Los globales llevan una `g` al final (`.rhxg`, `.nxg`, `.nxsg`, `.hspg`, `.hxsg`, `.ssg`, `.luaug`, `.luajg`, `.tscriptg`, `.tssg`, `.fssg`, `.escriptg`, `.mscriptg`, `.gdg`, `.vscriptg`...). Los `.luauc`, los `.luaj` y los `.zs` van donde van los `.lua` (también en el editor de charts, para los notetypes, y con `addLuaScript`). Desde Lua: `runRuleScript`, `runNXScript`, `runHScriptImproved`, `runHScriptPlus`, `runSScript`, `runLuau`, `runLuaJ`, `runLuaJX`, `runTScript`, `runTScriptClassic`, `runFScript`, `runEScript`, `runMScript` y `runGDScript`. Cómo se escribe cada uno está en el [README de SKEngine](https://github.com/darnellpsych-funkin/FNF-SKEngine#tscript-tscript).

### Lua global (`.luag`)

Es el Lua de Psych, pero corre en todo el juego: en los menús y en las canciones, sin reiniciarse. Va en `mods/TuMod/scripts/` (por ejemplo `scripts/reloj.luag`) o en `scripts/global/`. Tiene las funciones de Psych que sirven en cualquier menú (`makeLuaSprite`, `makeLuaText`, `doTweenX`, `runTimer`, `playSound`, `getProperty`...), `switchState('MainMenuState')`, `resetState()` y las variables `curState`, `inSong` e `isGlobalScript`; en las canciones también recibe los callbacks de la canción, como un `.lua`. La lista completa está en el [README de SKEngine](https://github.com/darnellpsych-funkin/FNF-SKEngine#lua-global-luag).

### Nombres de Psych 0.6 en Lua

Los `.lua` hechos para Psych 0.6 que usan los nombres viejos, como `getPropertyFromClass('ClientPrefs', 'globalAntialiasing')` o `'MainMenuState'` sin el paquete, también funcionan: SK Slice busca la clase en los paquetes de Psych 1.0 y de P-Slice (`backend.ClientPrefs`, `mikolka.vslice.ui.MainMenuState`...) y las opciones en `ClientPrefs.data`.

## Mods de otros engines

Lo que SKEngine hace para jugar mods de otros engines también va llegando a SK Slice:

- **Mayúsculas en los nombres de los archivos**: si un archivo de un mod no está tal cual, se busca sin importar las mayúsculas en el mod cargado, en los mods globales y en `mods/` (en Linux y en Android importan: un mod hecho en Windows con `data/Bopeebo/Bopeebo-Hard.json` ahora carga). Las carpetas de las canciones también se reconocen aunque tengan espacios o signos: `Cool Song!` sirve para `cool-song`. La idea es de MultiSlice; el código está en `source/flux/mods/FluxModFiles.hx`.
- **Mods de V-Slice en el menú de mods**: si el mod no trae `pack.png` ni `pack.json`, se usan `_polymod_icon.png` (de cualquier tamaño, ajustado a 150x150) y el `title` y la `description` de `_polymod_meta.json`.
- **Mods de V-Slice** (fases 1 y 2): se pone la carpeta del mod (la que tiene `_polymod_meta.json`) en `mods/`. Semanas (`data/levels/*.json`, en Story Mode y Freeplay), canciones (`data/songs/<canción>/<canción>-metadata.json` y `-chart.json`, con todas las dificultades, cambios de BPM y cámara), variaciones (Erect y Nightmare como dificultades; los mixes como Pico Mix salen aparte en Freeplay), el audio con los nombres de V-Slice (`Inst-erect.ogg`, `Voices-bf.ogg`...), sus eventos (`PlayAnimation`, `ScrollSpeed`, `ZoomCamera`, `SetCameraBop`, `SetHealthIcon`, `SetTargetBopSpeed`, `Subtitles` y los `ChangeCharacter` de los mods), personajes (`data/characters/<id>.json`: `sparrow`, `multisparrow` y `packer`) y escenarios (`data/stages/<id>.json`: props, `danceEvery`, `zIndex`, los lugares y offsets de los personajes) cuando no hay uno de Psych, y el game over con el mismo personaje. Los archivos de `shared/` del mod se encuentran solos. Detalles en el [README de SKEngine](https://github.com/darnellpsych-funkin/FNF-SKEngine#mods-de-v-slice-fases-1-y-2-canciones-personajes-y-escenarios). Para desactivarlo, comenta `FLUX_VSLICE` en `Project.xml`.
- **Módulos de V-Slice** (`.hxc`, fase 5; solo en PC, con RuleScript): las clases que hacen `extends Module`, los tipos de nota (`extends NoteKind`) y los eventos con script (`extends SongEvent`), de todos los mods activos, con los eventos de V-Slice en todo el juego (`onCreate`, `onUpdate`, `onStateChangeBegin`...) y en las canciones (`onSongLoaded`, `onCountdownStart`, `onNoteHit`, `onNoteMiss`, `onSongEvent`, `onPause`, `onGameOver`...). `event.cancel()` frena lo que haría el juego, los nombres de V-Slice (`PlayState.instance`, `playerStrumline`, `currentStage`, `Save.instance.modOptions`...) se traducen, y en el menú de pausa de P-Slice un módulo puede agregar opciones con `currentMenuEntries` y `clearAndAddMenuEntries()` (como el botplay de V-Slice; si un módulo pide no guardar el puntaje, no se guarda). Detalles y límites en el [README de SKEngine](https://github.com/darnellpsych-funkin/FNF-SKEngine#m%C3%B3dulos-de-v-slice-hxc-fase-5). Para desactivarlos, comenta `FLUX_VSLICE_SCRIPTS` en `Project.xml`.
- **Mods de [NightmareVision](https://github.com/NMVTeam/NightmareVision)** (fork de Psych del NMV Team): se ponen en `mods/` como cualquier mod. SK Slice busca sus archivos en las carpetas de NightmareVision cuando no los encuentra donde los pone Psych: charts en `songs/<canción>/` (2025), `songs/<canción>/data/` y `songs/<canción>/charts/` (2026), audio en `songs/<canción>/audio/` (las voces del oponente como `Voices-opp`), `data/characters/`, `data/stages/<x>/data.json` y `script.hx`, `data/weeks/` (las dificultades pueden venir en una lista), `data/events/`, `data/notetypes/` y `meta.json` (nombre, descripción, global e ícono). Sus scripts `.hx` tienen las clases y los `import` de NightmareVision (`funkin.states.PlayState`, `funkin.backend.Conductor`...), `onLoad`, `onTrigger` en los eventos y `hit` en los tipos de nota, y están sus eventos de cámara (`Camera Zoom`, `Set Cam Zoom`, `Set Cam Pos`, `HUD Fade`, `Camera Fade`, `Set Camera Target` y `Set Camera Zoom`). Solo pasa en los mods que son de NightmareVision. Detalles en el [README de SKEngine](https://github.com/darnellpsych-funkin/FNF-SKEngine#mods-de-nightmarevision); el código está en `source/flux/nightmarevision/` (para desactivarlo, comenta `FLUX_NIGHTMAREVISION` en `Project.xml`).
- **Mods de [Codename Engine](https://github.com/CodenameCrew/CodenameEngine)** (fase 1): se copia la carpeta del mod a `mods/` tal cual. Personajes (`data/characters/<nombre>.xml`), escenarios (`data/stages/<nombre>.xml`) y semanas (`data/weeks/weeks/*.xml`, con el orden de `weeks.txt`) cuando no hay uno de Psych con ese nombre, y los eventos de Codename (`Camera Zoom`, `Camera Flash`, `Camera Modulo Change`, `HScript Call`, `Alt Animation Toggle`; los demás pasan a los de Psych). Los charts de Codename (`songs/<canción>/charts/`, `meta.json` y el audio de `song/`) se juegan con Moonchart (abajo). Detalles en el [README de SKEngine](https://github.com/darnellpsych-funkin/FNF-SKEngine#mods-de-codename-engine-fase-1); código: `source/flux/codename/` (para desactivarlo, comenta `FLUX_CODENAME` en `Project.xml`).
- **Mods de [LuaSlice](https://github.com/Fla-man-Max/LuaSlice)** (el fork de V-Slice con Lua de Fla-man-Max; solo en PC, con los módulos de V-Slice): los `.lua` y `.luag` de sus mods corren con la API de LuaSlice (adaptada de su código, Apache 2.0), en las canciones (`global.lua`, `scripts/`, los de la canción, el escenario y los personajes) y en los menús (`scripts/menu`, `scripts/freeplay` en el freeplay de P-Slice, `scripts/story`, `scripts/options` con sus páginas en Opciones y `<Clase>.luag`), con los eventos de V-Slice como tablas, y los `.luap`/`.luapg` (Lua de Psych en sus carpetas). En un mod de LuaSlice, los `.lua` de Psych no se cargan aparte (si son de Psych, pon `"luaslice": false` en su `_polymod_meta.json`). Detalles en el [README de SKEngine](https://github.com/darnellpsych-funkin/FNF-SKEngine#mods-de-luaslice-lua-y-luag). Para desactivarlo, comenta `FLUX_LUASLICE` en `Project.xml`.
- **Mods de [Dave Engine](https://github.com/T5mpler/VsDnB-Volume1)** (VS Dave and Bambi Volume 1, Polymod): se copia la carpeta del mod a `mods/`; los mods de fans también necesitan VsDnB Volume 1 como mod (`assets/preload/` en `mods/VsDnB/`, `assets/shared/` en `mods/VsDnB/shared/` y `assets/songs/` en `mods/VsDnB/songs/`). Canciones (`data/songs/<id>/<id>-metadata.json` y `-chart.json`, y cada `-chart-<variación>.json` como una dificultad más) en una semana "<mod> (Dave Engine)" del Freeplay, los íconos de `images/iconGrid/`, y en PC (con RuleScript) sus personajes (`data/characters/<id>.json` + `scripts/characters/<id>.hxc`), escenarios (`data/stages/<id>.json` + `scripts/stages/<id>.hxc`), módulos (`scripts/modules/`, `SongModule` y `Module`), textos (`locale/`) y lo del PlayState de Dave para los scripts (`switchDad`, `camGameZoom`, `ghostTapping`...). Detalles y lo que todavía no está en el [README de SKEngine](https://github.com/darnellpsych-funkin/FNF-SKEngine#mods-de-dave-engine-vs-dave-and-bambi-volume-1). Para desactivarlo, comenta `FLUX_DAVE` en `Project.xml` (o `FLUX_DAVE_SCRIPTS` para dejar solo las canciones).
- **Charts de otros juegos** con [Moonchart 0.5.1](https://github.com/MaybeMaru/moonchart) (de MaybeMaru, MIT, incluido en `source/flux/vendor/moonchart`; solo en PC): si una canción no tiene chart de Psych, se busca en `data/<canción>/` y `songs/<canción>/` uno de osu!mania (`.osu`, 4 teclas), Quaver (`.qua`, 4 teclas), StepMania (`.sm`/`.ssc`, `dance-single`) o Codename (`charts/<dificultad>.json` y `meta.json`). La canción va en una semana con esas dificultades, y el audio es el que pide el chart o `Inst.ogg` (en `.ogg` o `.wav`; los `.mp3` de osu! hay que pasarlos a `.ogg` por ahora). En el editor de charts, Ctrl+S lo guarda como chart de Psych al lado del original. Detalles en el [README de SKEngine](https://github.com/darnellpsych-funkin/FNF-SKEngine#charts-de-otros-juegos-moonchart); para desactivarlo, comenta `MOONCHART_ALLOWED` en `Project.xml`.

## Texturas `.astc`

Los mods hechos para celular traen a veces sus imágenes como `.astc` (comprimidas para la placa de video) en vez de `.png`, con el mismo nombre: `BOYFRIEND.astc` para `BOYFRIEND.png`.

- **En el celular** se cargan como en P-Slice: si está el `.astc`, se usa ese.
- **En la PC también sirven, y también ahorran memoria.** Las placas de video de PC no leen ASTC, así que SK Slice los pasa a DXT mientras carga (en varios hilos: una imagen de 3540x3888 tarda unos 0,2 segundos con dos). En la memoria ocupan 4 veces menos que un `.png` (8 si no tienen transparencia). Si están los dos, se usa el `.png`.
- Los íconos, las notas y todo lo que Psych busca por el `.png` se encuentran aunque el mod solo traiga el `.astc`, en la PC y en el celular.
- Los scripts no les pueden leer los puntos (`getPixelColor`). En la PC, con `Paths.image(imagen, null, false)` el `.astc` se decodifica como un `.png`, con sus puntos.
- Para compilar sin esto, comenta `ATSC_SUPPORT` en `Project.xml`. Código: `source/flux/graphics/FluxDXT.hx`, `source/flux/vendor/texture2ddecoder/` y `stb_dxt/`.

## Multi-Keys (de 4 a 17 teclas, y hasta 1000; en PC)

Igual que en SKEngine: cualquier canción se puede jugar con más (o menos) teclas, como en Psych Online. En Freeplay abre **Gameplay Changers** y en **Multi-Keys** elige con izquierda/derecha:

- `Chart`: las teclas que trae el chart (4 en las canciones normales).
- `4K` a `17K`: convierte la canción a esa cantidad de teclas.
- `18K` a `1000K`: como en los videos de 1000 teclas. No hay controles para tantas teclas, así que se juega con **botplay** (no guarda puntaje ni completa semanas).

La conversión respeta la dirección de cada flecha, mantiene los jacks y los acordes, no pone notas encima de una sostenida y siempre sale igual para la misma canción.

- **Celular**: los controles táctiles de P-Slice tienen 4 carriles, así que ahí se juega siempre en 4 teclas: la opción no aparece, y los charts de más teclas se convierten a 4.
- **Controles**: en Opciones > Controles, **Q/E** (con mando, los gatillos) cambia entre 4K, 5K... 17K. "Reset to Default Keys" en esas páginas solo reinicia las de esa cantidad de teclas. Las teclas de cada cantidad están en la tabla del [README de SKEngine](https://github.com/darnellpsych-funkin/FNF-SKEngine#multi-keys-de-4-a-17-teclas-y-hasta-1000). Si una nota usa la R (la tecla de reinicio), en esa canción la R no te mata.
- **Colores**: izquierda, abajo, arriba y derecha usan tus colores de "Note Colors"; las teclas extra usan amarillo, violeta, rojo oscuro y azul oscuro, y el centro (●) es un círculo blanco (`images/noteSkins/NOTE_circle` y `images/pixelUI/noteSkins/NOTE_circle`; una skin puede traer el suyo como `<skin>-circle.png/.xml`).
- **Charts de más teclas**: se juegan tal cual con `"keyCount": 7` en el JSON, o con el `mania` de Psych Extra Keys (`mania + 1` teclas) o del mod de Shaggy (0 = 4K, 1 = 6K, 2 = 7K, 3 = 9K, 4 = 5K). Los charts viejos con `mustHitSection` también.
- Las coberturas de las notas largas de P-Slice se achican con las flechas y quedan centradas. En 4K todo queda igual que en P-Slice.
- **Scripts**: en Lua está la variable `keyCount`; en HScript, `FluxKeys.current` (con `import flux.keys.FluxKeys;`) y `FluxKeys.chartCount` (las teclas del chart). Ejemplo: [`multikeys.lua`](https://github.com/darnellpsych-funkin/FNF-SKEngine/blob/main/docs/flux-examples/multikeys.lua) de SKEngine.
- Los dos lados juegan con la misma cantidad de teclas, y el editor de charts sigue siendo de 4K. Código: `source/flux/keys/`.

## Modcharts

Los mismos de SKEngine, incluidos en `source/flux/vendor` (en PC y en el celular):

- **[FunkinModchart 1.2.5](https://github.com/TheoDevelops/FunkinModchart)**: efectos como los de NotITG en las flechas (`drunk`, `tipsy`, `reverse`, `beat`, `stealth`...), que cambian en el beat que quieras y con eases.
- **[SKModChart](https://github.com/darnellpsych-funkin/FluxModChart)**: juega los modcharts hechos con [Modcharting Tools](https://github.com/TheZoroForce240/FNF-Modcharting-Tools), el de los mods de Psych 0.6.3 y 0.7, sin cambiar nada del mod: el `modchart.json` de la canción, `customMods/*.hx` y las funciones `startMod`, `set`, `ease`...

```lua
-- data/mi-cancion/modchart.lua
function onCreatePost()
	addModifier('drunk')
	easeModifier('drunk', 8, 4, 1, 'quadOut', 1) -- en el beat 8, en 4 beats; 1 es el jugador y 0 el oponente
	easeModifier('drunk', 24, 2, 0, 'quadIn', 1)
end
```

En un `.luajxx` se escribe suelto, sin esperar a que estén las flechas:

```lua
ease {8, 4, 'quadOut', 1, 'drunk'}
func {24, () -> cameraFlash('hud', 'FFFFFF', 1)}
reset {24, 2, 'quadIn'}
```

En los otros lenguajes, `startModchart()` devuelve el `Manager` de FunkinModchart. Todas las funciones están en el [README de SKEngine](https://github.com/darnellpsych-funkin/FNF-SKEngine#modcharts-funkinmodchart), con ejemplos. Las coberturas de las notas largas de P-Slice siguen a las flechas. Para desactivarlos, comenta `MODCHARTS_ALLOWED` en `Project.xml`.

## 3D (FoxLite)

SK Slice trae [FoxLite 0.3.0](https://github.com/dwdvIl/foxlite) (el motor 3D para HaxeFlixel de dwdvIl, licencia MIT, incluido en `source/flux/vendor/foxlite`): modelos `.glb`, `.gltf` y `.obj`, animaciones, luces, sombras, cielo y niebla.

En Lua (y con los mismos nombres en los demás lenguajes, donde además devuelven el objeto):

```lua
function onCreate()
    make3DScene('escena')                                     -- la escena, con su cámara
    set3DSky('escena', 'cielo')                               -- images/cielo.png (panorámica), o un color: '87CEEB'
    make3DPlane('piso', 'escena', 30, 30, 'pasto', 8)         -- images/pasto.png, repetida 8 veces
    make3DModel('casa', 'escena', 'casa', 0, 0, -4, 1.5)      -- models/casa.glb en x, y, z, con su tamaño
    make3DModel('zorro', 'escena', 'zorro', -2, 0, 0)
    play3DAnimation('zorro', 'Run', true)
    make3DSprite('bf3d', 'escena', 'boyfriend', 2, 1.5, 0, 1) -- BF adentro de la escena, de 2 de alto
    add3DLight('sol', 'escena', 'sun', 'FFFFFF', 0.8, -50, 30, 0, true) -- con sombras
    set3DCamera('escena', 0, 2, 7, -8)                        -- x, y, z y los ángulos
    addLuaSprite('escena', false)                             -- atrás de los personajes
    setProperty('boyfriend.visible', false)                   -- el 2D: queda el de la escena
end

function onBeatHit()
    startTween('giro', 'casa', {angleY = curBeat * 90}, 0.3, {ease = 'quadOut'})
end
```

- **Medidas:** las del 3D, no píxeles: `y` es para arriba, y la cámara mira para el lado de las `z` negativas. Los ángulos van en grados.
- **Funciones:** `make3DScene(nombre, ancho, alto)`, `make3DModel(nombre, escena, archivo, x, y, z, tamaño)`, `make3DCube(nombre, escena, ancho, alto, largo, color o imagen, repetir)`, `make3DPlane(nombre, escena, ancho, largo, color o imagen, repetir, 'y')` (`'y'` es un piso; `'z'` y `'x'`, paredes), `make3DSprite(nombre, escena, sprite, alto, x, y, z, con luz)`, `make3DGroup(nombre, escena, x, y, z)`, `add3DLight(nombre, escena, tipo, color, fuerza, x, y, z, sombra)` (`sun`, `point`, `spot` o `area`; en `sun`, los tres números son sus ángulos), `set3DCamera(escena, x, y, z, ánguloX, ánguloY, ánguloZ, fov)`, `set3DCameraTarget(escena, x, y, z)`, `set3DPosition`, `set3DAngle`, `set3DScale`, `set3DColor`, `set3DTexture(objeto, imagen, repetir)`, `set3DAmbient(escena, color)`, `set3DFog(escena, color, desde, hasta)`, `set3DSky(escena, color o imagen)`, `play3DAnimation(objeto, animación, repetir, velocidad, al revés)`, `stop3DAnimation`, `get3DAnimations` y `remove3DObject`.
- Cada objeto queda como variable con su nombre: sirven `setProperty('casa.x', 3)`, `doTweenX`, `startTween`, `setProperty('casa.visible', false)`... La cámara de la escena es `escena.view` (`setProperty('escena.view.fov', 80)`), y la escena es un sprite (`alpha`, `cameras`, shaders).
- `add3DScene(escena, adelante)` agrega la escena al juego igual que `addLuaSprite`, y también sirve en los menús. Puede haber varias.
- Si anda lento, `make3DScene('escena', 640, 360)` dibuja con menos píxeles.
- **Con las clases de FoxLite** (para todo lo demás): `import foxlite.FoxScene;`, `import foxlite.loaders.FoxGLTFLoader;`... en `.hx`, `.hxs`, `.rhx`, `.flux`, `.luau` y los `.hxc` de V-Slice. En `.ss` y `.nx`, las listas de opciones como `FoxBlendMode` van con `importClass('foxlite.material.FoxBlendMode')`.
- Los personajes con atlas de Adobe Animate todavía no se pueden poner adentro de la escena.

**Formas**: `make3DShape(nombre, escena, forma, ancho, alto, color o imagen, repetir, lados)`, con `'sphere'`, `'cylinder'`, `'cone'`, `'torus'` o `'capsule'`.

**Física**: gravedad, un piso, y cajas y pelotas que chocan y rebotan. Es propia de SKEngine y anda también en el celular.

```lua
add3DPhysics('escena', 9.8, 0)                    -- cuánto cae todo, y la altura del piso (false: sin piso)
make3DShape('pelota', 'escena', 'sphere', 1, 1, 'FF3030')
set3DPosition('pelota', 0, 5, 0)
add3DBody('pelota', 1, 0.7)                       -- cuánto pesa y cuánto rebota
add3DBody('pared', 0)                             -- con 0 queda fija: los demás chocan con ella
push3D('pelota', 2, 5, 0)                         -- un golpe; set3DVelocity cambia la velocidad

function on3DHit(a, b, fuerza)                    -- algo chocó ('floor' es el piso)
    if a == 'pelota' and is3DGrounded('pelota') then playSound('golpe') end
end
```

**Sin escena**: `tilt3D('giro', 'boyfriend', ánguloX, ánguloY, z)` gira en 3D, con perspectiva, a un personaje, un texto o cualquier sprite. Queda como variable: `startTween('t', 'giro', {angleY = 360}, 2, {})`. También tiene `shade` (cuánto se oscurece al girar), `distance` (con menos, la perspectiva se nota más), `pivotX` y `pivotY`. Lo más corto es `set3DAngle('boyfriend', 0, 40)`.

**Pisos, techos y paredes que se deforman con la cámara** ([parallaxLT](https://github.com/GO-Miles/parallaxLT)):

```lua
makeParallaxSprite('suelo', 'tablas', -200, 640)                          -- images/tablas.png
setParallax('suelo', 0, 0, 0.95, 0.95, 1.3, 1.1, 'horizontal')            -- el centro, y el scrollFactor de atrás y de adelante
addLuaSprite('suelo', false)
```

**En LuaJ**, todo eso se escribe con objetos:

```lua
local mundo = escena3D {fondo = '182848', camara = {0, 3, 9, mira = {0, 1, 0}}}
mundo:piso {ancho = 30, largo = 30, imagen = 'pasto', repetir = 8}
local pelota = mundo:pelota {0, 6, 0, color = '30FF60', masa = 1, rebote = 0.8}
pelota:empujar(0, 5, 0)
```

Está explicado en [el README de LuaJ](https://github.com/darnellpsych-funkin/luaj#3d). Ejemplo: [`mundo3d.luaj`](https://github.com/darnellpsych-funkin/FNF-SKEngine/blob/main/docs/flux-examples/mundo3d.luaj).

**El 3D de Codename Engine y T-Bar Engine** (Flx3D, con las clases de Away3D) anda encima de FoxLite, también en el celular: `import flx3d.Flx3DView;`, `import away3d.entities.Mesh;`... en `.hx`, `.hxs`, `.rhx`, `.flux`, `.luau` y `.luaj`.

- Están `Flx3DView` (con `addModel`), `FlxView3D`, `Flx3DCamera`, `Flx3DUtil`, `ObjectContainer3D`, `Mesh`, `Sprite3D`, `SkyBox`, las formas (`CubeGeometry`, `PlaneGeometry`, `SphereGeometry`, `CylinderGeometry`, `ConeGeometry`, `TorusGeometry`, `CapsuleGeometry`), `ColorMaterial`, `TextureMaterial`, `DirectionalLight`, `PointLight`, `StaticLightPicker`, `Camera3D`, `PerspectiveLens`, `OrthographicLens`, `Loader3D` y `Cast`, con los mismos nombres, medidas y valores.
- Los modelos pueden ser `.obj`, `.glb` y `.gltf` (los `.glb` tienen además `mesh.play('Animación')`). Los `.dae`, `.awd`, `.md2` y `.md5` hay que pasarlos antes con Blender.
- No están las sombras de Away3D, los efectos de los materiales (`addMethod`), los `Segment` ni los animadores. Si un script usa algo que falta, sale en la pantalla.
- Ejemplo: [`flx3d.hx`](https://github.com/darnellpsych-funkin/FNF-SKEngine/blob/main/docs/flux-examples/flx3d.hx).

Los cambios que SKEngine le hace a FoxLite están en `source/flux/vendor/foxlite/README.md`: si algo del 3D falla en SKEngine, el aviso es para SKEngine y no para FoxLite. Para desactivarlo, comenta `FEATURE_FOXLITE` en `Project.xml`.

## Compilar

Igual que P-Slice (ver [Building](#building) más abajo): el setup de `setup/` (`windows.bat` en Windows, `unix.sh` en Mac y Linux) instala las librerías y después `lime test windows`. SK Slice suma tres librerías para NXScript y RuleScript (`hscript` 2.6.0, `rulescript` 0.2.0 y `nxscript` 0.5.8), que el setup ya instala.

Si también compilas SKEngine en la misma PC, corre `haxelib newrepo` en la carpeta de SK Slice antes del setup: P-Slice usa otras versiones de lime, openfl, flixel y hxcpp (las de git del setup), y con su propia carpeta de librerías no se pisan con las de SKEngine.

## Cambios respecto de P-Slice

- El nombre de la app es SK Slice Engine, con su propio paquete de Android (`com.darnellpsychfunkin.skslice`): se puede tener instalado junto con P-Slice.
- No busca actualizaciones de P-Slice (avisaría de versiones de P-Slice, no de SK Slice).
- En el celular no manda los errores al Firebase de P-Slice.

## Créditos

- [P-Slice Engine](https://github.com/Psych-Slice/P-Slice): mikolka9144 y los que colaboran en P-Slice (licencia Apache 2.0, en `LICENSE`).
- [Psych Engine](https://github.com/ShadowMario/FNF-PsychEngine): ShadowMario y su equipo.
- [SKEngine](https://github.com/darnellpsych-funkin/FNF-SKEngine), [FluxScript](https://github.com/darnellpsych-funkin/FluxScript) y [LuaJ](https://github.com/darnellpsych-funkin/luaj): darnellpsych-funkin.
- [Lua](https://www.lua.org), de Roberto Ierusalimschy, Waldemar Celes y Luiz Henrique de Figueiredo (PUC-Rio, MIT): LuaJ es un fork de Lua 5.5 (en `source/flux/vendor/luaj` con su licencia).
- [RuleScript](https://github.com/Kriptel/RuleScript) de Kriptel (MIT), [NxScript](https://github.com/senioritaelizabeth/NxScript) de senioritaelizabeth (MIT) y [hscript](https://github.com/HaxeFoundation/hscript) de la Haxe Foundation (MIT), como librerías.
- [hscript-improved](https://github.com/CodenameCrew/hscript-improved) (Codename Crew, sobre hscript de la Haxe Foundation, MIT), [hscript-plus](https://github.com/DleanJeans/hscript-plus) (Dlean Jeans, MIT) [SScript](https://github.com/ThomasDarkson/SScript) (Apache 2.0), [Luau](https://github.com/luau-lang/luau) (Roblox, MIT; también la licencia de Lua) y el transpilador de ZS de [ZS Engine](https://github.com/SuperHero2010/FNF-ZSEngine) (SuperHero2010, Apache 2.0): sus licencias están en sus carpetas de `source/flux/vendor`.
- [FoxLite](https://github.com/dwdvIl/foxlite) (el motor 3D) de dwdvIl, con ayuda de Kuru-Bot (MIT), en `source/flux/vendor/foxlite` con su licencia y la lista de lo que cambia SKEngine.
- [texture2ddecoder](https://github.com/K0lb3/texture2ddecoder) de K0lb3 (MIT; con código de [Ishotihadus](https://github.com/Ishotihadus/mikunyan), [Perfare](https://github.com/Perfare/AssetStudio) y [Maratyszcza](https://github.com/Maratyszcza/FP16)) y [stb_dxt](https://github.com/nothings/stb) de Fabian Giesen y Sean Barrett (dominio público o MIT): con los dos, los `.astc` pasan a DXT en la PC (en `source/flux/vendor/texture2ddecoder` y `stb_dxt`).
- [parallaxLT](https://github.com/GO-Miles/parallaxLT) (los pisos y paredes de `makeParallaxSprite`) de It'z Miles (Apache 2.0), en `source/flux/vendor/parallaxlt` con su licencia.
- [flixel-perspective](https://github.com/Blossomical/flixel-perspective) de Blossomical y [FlxPerspective](https://github.com/TheZoroForce240/FlxPerspective) de TheZoroForce240 (MIT): de ahí sale la idea de `tilt3D`. La de ponerle física a FoxLite es de [FoxPhysX](https://github.com/ZSolarDev/FoxPhysX), de ZSolarDev (MIT).
- [Flx3D](https://github.com/lunarcleint/3D-HaxeFlixel) de lunarcleint y Ne_Eo (MIT), y [Away3D](https://github.com/openfl/away3d) (Apache 2.0): SKEngine tiene sus clases más usadas hechas de nuevo encima de FoxLite, con sus mismos nombres y medidas (`source/flux/foxlite/away/`).
- [FunkinModchart](https://github.com/TheoDevelops/FunkinModchart) de TheoDevelops (Apache 2.0), en `source/flux/vendor/funkinmodchart`, y [SKModChart](https://github.com/darnellpsych-funkin/FluxModChart), basado en [Modcharting Tools](https://github.com/TheZoroForce240/FNF-Modcharting-Tools) (TheZoroForce240, UncertainProd) y sus forks (EdwhakKB, Vortex2Oblivion y Glowsoony; Apache 2.0), en `source/flux/vendor/skmodchart` con sus licencias.
- Visual Script está basado en [VisualScriptEngine](https://github.com/kovacsv/VisualScriptEngine) de Viktor Kovacs (su licencia está en `source/flux/visualscript`).
- Los lenguajes de `source/flux/langs` son de sus autores (TScript de Tobias Glasmachers, el TScript clásico de Kevery, FScript de Magnus Opera, EScript de Claudius Jähn, mscript de Chris Rink y GDScript de Juan Linietsky, Ariel Manzur y los colaboradores de [Godot Engine](https://godotengine.org), MIT); SKEngine los hizo de cero en Haxe siguiendo su documentación. No hay código de Godot, y SKEngine no es parte de Godot.

---

<!--
*** Thanks for checking out the Best-README-Template. If you have a suggestion
*** that would make this better, please fork the repo and create a pull request
*** or simply open an issue with the tag "enhancement".
*** Don't forget to give the project a star!
*** Thanks again! Now go create something AMAZING! :D
-->



<!-- PROJECT SHIELDS -->
[![Contributors][contributors-shield]][contributors-url]
[![Forks][forks-shield]][forks-url]
[![Stargazers][stars-shield]][stars-url]
[![Issues][issues-shield]][issues-url]
[![MIT License][license-shield]][license-url]



<!-- PROJECT LOGO -->
<br />
<div align="center">
  <a href="https://github.com/Psych-Slice/P-Slice">
    <img src="art/banner.png" alt="Logo" width="300" height="200">
  </a>

<h3 align="center">P-Slice Engine</h3>

  <p align="center">
    Crossover between Psych Engine and newer versions of FNF (also known as V-Slice)
    <br />
    <a href="https://github.com/Psych-Slice/P-Slice/wiki"><strong>Explore the Wiki »</strong></a>
    <br />
    <br />
    ·
    <a href="https://github.com/Psych-Slice/P-Slice/issues">Report Bug or Request Feature</a>
    ·
    <a href="https://github.com/Psych-Slice/P-Slice/pulls">Create Pull Request</a>
  </p>
</div>

#### Made With
<img src="https://img.shields.io/badge/-HAXE-262626.svg?logo=haxe&style=for-the-badge">


<!-- ABOUT THE PROJECT -->
## About

P-Slice engine is a crossover between Psych Engine and the newest version of Friday Night Funkin.

It's meant to bring new visuals and features from newer versions of FNF and make changes to the existing ones to make them feel closer to the ones in the V-Slice.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Features
| V-Slice's freeplay menu | Results screen|
|-|-|
|![](https://github.com/Psych-Slice/misc/blob/main/showcase/freeplay.png?raw=true) | ![](https://github.com/Psych-Slice/misc/blob/main/showcase/result.png?raw=true)|
|Character selector|Pausable cutscenes|
|![](https://github.com/Psych-Slice/misc/blob/main/showcase/character.png?raw=true)|![](https://github.com/Psych-Slice/misc/blob/main/showcase/pause.png?raw=true)|
|Pico|Player editor|
|![](https://github.com/Psych-Slice/misc/blob/main/showcase/pico.png?raw=true)|![](https://github.com/Psych-Slice/misc/blob/main/showcase/playerEditor.png?raw=true)|
<!-- GETTING STARTED -->
## Getting Started

Pre-built engine can be downloaded from [GameBanana](https://gamebanana.com/mods/535203).
Also, Nightly/Beta builds can be downloaded from [Github Actions](https://github.com/Psych-Slice/P-Slice/actions/workflows/main.yml). (You need to make a Github account.)


If you wanna compile this engine, Please check out <a href="#build">here!</a>

<a id="build"></a>
## Building
### Dependencies
* git
* (Windows-only) Microsoft Visual Studio Community
* (Linux-only) VLC
* Haxe (4.3.6 or greater)


(If you are using windows)
After installing git, it is RECOMMENDED that you open up a command prompt window and type the following
  ```sh
  curl -# -O https://download.visualstudio.microsoft.com/download/pr/3105fcfe-e771-41d6-9a1c-fc971e7d03a7/8eb13958dc429a6e6f7e0d6704d43a55f18d02a253608351b6bf6723ffdaf24e/vs_Community.exe
vs_Community.exe --add Microsoft.VisualStudio.Component.VC.Tools.x86.x64 --add Microsoft.VisualStudio.Component.Windows10SDK.19041 -p
  ```

head into the setup folder located in the root directory of this repository, and execute the setup script:
- ```Windows.bat```  for Windows.
- ```Unix.sh``` for Mac/Linux.


Run
   ```sh
   lime test <platform>
   ```
   where ```<platform>``` gets replaced with windows, linux, or mac (I also like to add ```-final``` flag, but you should be fine without it)

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- CONTRIBUTING -->
## Contributing

### Branches
`master` is the repository's main branch. It contains a PE 1.0 flavor of P-Slice and is the most maintained version.

`master-dev` same as `master`, but it is used for development so it might contain less stable builds.

`pe-0.6.3` works the same way, but built on Psych 0.6.3. Note that it may contain some bugs not present in the master version.

`pe-0.6.3-dev` same as `pe-0.6.3`, but it is used for development so it might contain less stable builds.

<p align="right">(<a href="#readme-top">back to top</a>)</p>


<!-- LICENSE -->
## License

Distributed under the Apache License 2.0. See [Licence](https://github.com/Psych-Slice/blob/P-Slice/master/LICENSE) for more information.

<p align="right">(<a href="#readme-top">back to top</a>)</p>



<!-- MARKDOWN LINKS & IMAGES -->
<!-- https://www.markdownguide.org/basic-syntax/#reference-style-links -->
[contributors-shield]: https://img.shields.io/github/contributors/Psych-Slice/P-Slice.svg?style=for-the-badge
[contributors-url]: https://github.com/Psych-Slice/P-Slice/graphs/contributors
[forks-shield]: https://img.shields.io/github/forks/Psych-Slice/P-Slice.svg?style=for-the-badge
[forks-url]: https://github.com/Psych-Slice/P-Slice/forks
[https://github.com/Psych-Slice/P-Slice/forks]: https://github.com/Psych-Slice/P-Slice/network/members
[stars-shield]: https://img.shields.io/github/stars/Psych-Slice/P-Slice.svg?style=for-the-badge
[stars-url]: https://github.com/Psych-Slice/P-Slice/stargazers
[issues-shield]: https://img.shields.io/github/issues/Psych-Slice/P-Slice.svg?style=for-the-badge
[issues-url]: https://github.com/Psych-Slice/P-Slice/issues
[license-shield]: https://img.shields.io/github/license/Psych-Slice/P-Slice.svg?style=for-the-badge
[license-url]: https://github.com/Psych-Slice/P-Slice/blob/master/LICENSE.txt!
