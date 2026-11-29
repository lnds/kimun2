# km2

Métricas de código sobre árboles de sintaxis: el sucesor de [km (Kimün)](https://github.com/lnds/kimun), escrito en [kaikai](https://github.com/lnds/kaikai) y que analiza con [tree-sitter](https://tree-sitter.github.io/).

km2 apunta a reemplazar a `km` sin cambios para quien lo usa: los mismos comandos, flags, formatos de salida, esquema JSON y `.kimun.toml`, con mejores mediciones donde un árbol de sintaxis ve lo que una lectura léxica no alcanza. Hasta llegar a la paridad, `km` sigue siendo la herramienta a usar.

Estado: `loc`, `indent`, `dups`, `churn`, `age`, `authors` y `tc` están portados, con todas las opciones y formatos de sus pares en `km`. `cycom`, `cogcom`, `hal`, `mi` y `miv` están portados para Rust, Elixir y Kaikai, los lenguajes que km2 analiza; `km cycom`, `km cogcom`, `km hal`, `km mi` y `km miv` miden además una treintena de lenguajes que km2 deja fuera hasta incorporar sus gramáticas. Los demás comandos todavía no están implementados.

## Compilación

Requiere kaikai 0.201.3 (`.kaikai-version`), `km` y `jq` para el control de calidad, y `git` para `loc --by-author`, `dups --fail-on-increase`, `churn`, `age` y `authors`.

```sh
make build   # ./km2
make test
make ci      # formato, lint, compilación, tests, control de calidad con km y km2, tests diferenciales contra km
make corpus  # el corpus de lenguajes: lo descarga y lo compara con km (red, varios GB)
```

El corpus de lenguajes, `tests/corpus/repos.tsv`, lista dos repositorios reales por lenguaje, cada uno fijado a un commit. `tools/corpus.sh` los clona en `~/.cache/km2-corpus` (`$KM2_CORPUS`), compara `loc` de cada uno con km y, con `files OWNER/REPO`, acota una diferencia hasta el archivo.

## km frente a km2

Cada valor que km2 informa distinto de `km` porque mide mejor, y por qué. Cada uno está fijado por un fixture en `fixtures/<comando>/differ`; `fixtures/<comando>/same` reúne lo que ambos informan igual.

| Comando | Campo | km | km2 | Razón |
|---|---|---|---|---|
| `cycom` | `complexity` | una rama por el `\|\|` de una clausura sin parámetros (`\|\| 0`) y por `&&` en un patrón o tipo de referencia (`\|&&b\|`, `&&str`) | ninguna | Ninguno es una decisión: el árbol distingue una clausura y una referencia de un operador booleano. |
| `cycom` | `functions` | una función por cada `fn` escrito en el cuerpo de un `macro_rules!` | ninguna; el cuerpo de la macro cuenta en `<file>` | El cuerpo de una macro es una plantilla, no una función del archivo. |
| `cycom` | `functions`, `complexity` | el cuerpo de una función cuya firma o cabeza ocupa varias líneas (cotas y `where` de Rust, un `= match f(` de kaikai con sus argumentos abajo) contado en `<file>` | contado en la función | El árbol da la extensión de la función, como sea que esté escrita. |
| `cycom` | `complexity` | ninguna rama por los brazos de un `match` en una función escrita en una línea | sus brazos | km omite la flecha que sigue a `fn` en su línea, una regla para las funciones anónimas de Elixir. |
| `cycom` | `complexity` | una rama por una palabra clave en el texto de un sigil de Elixir que interpola (`~s\|path for #{x}\|`) | ninguna | El texto de un sigil es un literal; solo se ejecuta lo que interpola. |
| `cycom` | `name` | `r` para una función nombrada con un identificador crudo (`r#async`) | `r#async` | El nombre como está escrito. |
| `cycom` | `name` | un nombre de Elixir sin su `?` o `!` (`valid`) | `valid?` | El nombre como está escrito. |
| `cycom` | `complexity` | ninguna rama por el código interpolado en un string de Elixir (`"#{a \|\| b}"`) | sus ramas | El código interpolado se ejecuta. La documentación (`@doc`, `@moduledoc`, `@typedoc`) sigue sin contar. |
| `cycom` | `complexity` | una cláusula de Elixir cuyo último patrón es `_` (`:exit, _ ->`) tomada por comodín | una rama | Solo una cláusula del patrón único `_` acepta cualquier valor. |
| `cycom` | `functions` | una declaración `extern` de kaikai en varias líneas como función, y las funciones de una línea que la siguen, perdidas | las funciones con cuerpo | Un `extern` no tiene cuerpo. |
| `cogcom` | `functions`, `name`, `complexity` | las funciones, nombres y texto de sigilos de `km cycom` | los del `cycom` de km2 | `cogcom` lee sus funciones de la consulta `cycom`: las filas de `cycom` de más arriba sobre funciones, nombres y sigilos valen igual. |
| `cogcom` | `complexity` | un operador booleano por `&&` en un patrón o tipo de referencia (`\|&&b\|`, `&&str`), y por `\|\|` separando las repeticiones del patrón de una macro (`$($f:ident)\|\|*`) | ninguno | Una referencia no es un operador booleano, como en `cycom`, y el patrón de una macro no es código; un separador en la expansión, que se expande a una secuencia (`$(c)&&*`), cuenta. |
| `cogcom` | `complexity` | el bloque tras la guarda de un brazo un nivel más adentro, o el bloque del brazo siguiente cuando el brazo con guarda no tiene (`Some(v) if v > 0 => v,`), en Rust y Kaikai | el anidamiento del brazo | Una guarda es una condición de su brazo y no abre bloque; km toma la siguiente llave que lee por la de la guarda. |
| `cogcom` | `complexity` | sin anidamiento para el bloque de un `match`, `if` o bucle escrito dentro de paréntesis (`.map(\|c\| match c {`) | un nivel | km anida el bloque de una palabra clave solo fuera de paréntesis, para saltar las llaves de un patrón; el árbol distingue un bloque de un patrón. |
| `cogcom` | `complexity` | sin anidamiento para el bloque de una clausura de Rust sin parámetros (`\|\| {`) o con tipo de retorno (`\|x\| -> T {`) | un nivel, como toda clausura cuyo cuerpo es un bloque | km reconoce una clausura por una barra justo antes de la llave. |
| `cogcom` | `complexity` | las llaves de un patrón tomadas por el bloque de su bucle (`for Point { x, y } in ps {`), cuyo bloque entonces no anida nada | el bloque anida | El árbol distingue las llaves de un patrón de un bloque. |
| `cogcom` | `complexity` | una secuencia nueva de operadores booleanos tras cada coma, también dentro de un operando (`a && f(x, y) && b`: 2); una sola secuencia a través de una clausura (`a && v.all(\|x\| x && b)`: 1) | una secuencia por expresión (1); una expresión dentro de un operando es la suya (2) | Una secuencia es la serie de operadores de una expresión; el árbol da la expresión, tengan sus operandos las comas que tengan. |
| `cogcom` | `complexity` | sin anidamiento para el cuerpo de una función de Kaikai escrito tras `=` (`= match x {`, `= handle {`) | un nivel, como en un cuerpo escrito entre llaves | km toma la primera llave de una función por su cuerpo. |
| `cogcom` | `complexity` | sin anidamiento para el código de Elixir dentro de un paréntesis abierto (un `fn` o bloque `do` pasado entre los paréntesis de una llamada, `Enum.map(xs, fn x ->`), ni para un `fn` escrito en una línea | un nivel por cada `fn` y bloque `do` | km lee una línea dentro de paréntesis con el anidamiento de la línea que los abrió; una función anónima anida su cuerpo, como dice la regla de km para Elixir, esté donde esté escrita. |
| `cogcom` | `complexity` | una guarda de Elixir en su propia línea contada (`when a and b`), y un cuerpo en la línea de la cabeza no (`def f(x), do: a and b`) | nada de una cabeza en ninguna línea; un cuerpo `do:` cuenta | km salta la primera línea de una declaración; el árbol da la cabeza y el cuerpo. |
| `cogcom` | `complexity` | un operador booleano en el `&&&` de bits de Elixir | ninguno | `&&&` es el y de bits. |
| `cogcom` | `complexity` | sin incremento por código interpolado en un string de Elixir (`"#{a \|\| b}"`) | sus incrementos | El código interpolado se ejecuta, como en `cycom`. |
| `hal` | `*_operators` | un `>>` donde cierran genéricos anidados (`Box<dyn Error>>`) | dos `>` | Cada `>` cierra un genérico; ninguno desplaza. |
| `hal` | `*_operators` | un `&&` en un tipo o patrón de referencia (`&&str`, `\|&&c\|`) y un `\|\|` por las barras de una clausura sin parámetros | dos `&`, dos `\|` | Ninguno es un operador booleano: el árbol distingue una referencia y una clausura de uno. |
| `hal` | `*_operators`, `*_operands` | un real partido en su punto o signo (Rust `0.5`, `1e-6`, Kaikai y Elixir `1.0e3`: dos operandos y un operador) | un operando | Un real es un solo literal. |
| `hal` | `*_operands` | la `b` de un literal de bytes (`b'('`, `b"x"`) | ninguno, como para cualquier string o carácter | El prefijo es parte del literal. |
| `hal` | `*_operators`, `*_operands` | un identificador crudo leído como `r`, `#` y una palabra clave (`r#as`) | un operando | El nombre como está escrito. |
| `hal` | `*_operators`, `*_operands` | `macro_rules!` como operando y `!`; el `$self` de una macro como nada | nada por `macro_rules!`, como por `fn`; `$self` un operando | `macro_rules!` declara una macro; `$self` es una variable de macro, no `self`. |
| `hal` | `*_operators`, `*_operands` | nada por el código interpolado en un string de Kaikai o Elixir (`"#{n + 1}"`) | sus operadores y operandos | El código interpolado se ejecuta, como en `cycom`. |
| `hal` | `*_operators` | dos operadores por cada apertura de Kaikai escrita como un solo token: un import selectivo, un mapa, un conjunto (`.{`, `%{`, `%[`) | uno | El lenguaje escribe cada una como un solo token. |
| `hal` | `*_operators`, `*_operands` | nada por un atributo de Kaikai que no sea `#[doc]` (`#[inline]`), leído como comentario | sus operadores y operandos | Un atributo es código; `#` abre un comentario solo cuando no lo sigue `[`. Un `#[doc]` queda fuera, como documentación. |
| `hal` | `*_operators`, `*_operands` | `initially`, `finally` y `return` de un handler de Kaikai como operandos; un valor llamado `unit` como nada | `initially`, `finally` y `return` operadores, como lo son `handle` y `with`; `unit` un operando | Dirigen el flujo de un handler; un nombre es un operando, se lea como se lea. |
| `hal` | `*_operands` | las palabras clave de declaración de Kaikai que faltan en la lista de km (`theory`, `kind`, `builtin`, `over`, `opaque`, `default`) como operandos | nada, como para `type` y `effect` | Declaran, no calculan. Las cuatro primeras son propias de la stdlib; el fixture fija `opaque` y `default`. |
| `hal` | `*_operators`, `*_operands` | un átomo, una clave de keyword o un alias con puntos de Elixir partido en su `:` o `.` (`:ok`, `size:`, `Shop.Cart`), y `do:`/`else:` contados como los operadores `do`/`else` | un operando cada uno | Cada uno es un solo literal: un átomo, que también son una clave de keyword y un alias. |
| `hal` | `*_operators`, `*_operands` | un nombre de Elixir terminado en `!` leído como el nombre y el operador `!` (`fetch!`); uno terminado en `?`, sin él | un operando, el nombre como está escrito | El nombre como está escrito, como en `cycom`. |
| `hal` | `*_operators`, `*_operands` | los delimitadores y la letra de un sigil de Elixir (`~r/a+b/i`, `~w(x y)`) | nada, como para un string; lo que interpola cuenta | Un sigil es un literal. |
| `hal` | `*_operators`, `*_operands` | el `not in` de Elixir como dos operadores; un `not` llamado como función (`Kernel.not(x)`) como el operador; `...` como operador | `not in` un operador; ese `not` y `...` operandos | `not in` es un solo operador; los otros dos son nombres. |
| `mi` | `halstead_volume`, `cyclomatic_complexity`, `mi_score`, `level` | el índice del volumen y la complejidad de km | el de los de km2 | `mi` no tiene diferencias propias: difiere donde una fila de `hal` o `cycom` de más arriba cambia el volumen o la complejidad de un archivo, y sus líneas de código son las de km. |
| `miv` | `halstead_volume`, `cyclomatic_complexity`, `mi_woc`, `mi_score`, `level` | el índice del volumen y la complejidad de km | el de los de km2 | `miv` tampoco tiene diferencias propias: difiere donde una fila de `hal` o `cycom` de más arriba cambia el volumen o la complejidad de un archivo. Sus líneas de código y de comentario son las de km, y también `comment_percent` y `mi_cw`. |
| `dups` | código de salida de `--fail-on-increase` con `[walk] submodules = true`, cuando el árbol de trabajo tiene un repositorio anidado o la ref registra un submódulo bajo la ruta analizada o que la contiene | la compuerta, leyendo cada submódulo en el commit que registra la ref (lo deja fuera en ambos lados, con un aviso, si no está descargado) | `error: --fail-on-increase does not read submodules at a ref yet`, salida 1 | km2 todavía no lee submódulos en una ref (lnds/kimun2#40); negarse evita que compare archivos distintos. Fijado en `tools/diff-refs.sh`: un submódulo presente, eliminado, sin descargar, que contiene la ruta analizada y bajo un directorio llamado `:dir`. Con `submodules = false`, el valor por omisión, ambos se detienen en los repositorios anidados en los dos lados y coinciden. |

## Brechas conocidas

Donde km2 todavía no se comporta como `km` porque a kaikai o a ahu le falta algo que necesita. Cada brecha está reportada aguas arriba y se cierra cuando sale la versión que la resuelve.

| Comportamiento | km | km2 | Aguas arriba |
|---|---|---|---|
| `churn`, `age`: un renombre cerca del umbral de similitud del 50 % | lo sigue según puntúa libgit2 | lo sigue según puntúa `git log -M` | km2 lee la historia con el programa `git`; kaikai no tiene enlace a libgit2. En `lnds/kaikai`, difieren 5 de 879 archivos. |
| `authors`: `last_active` de un autor cuyos commits comparten la fecha de commit | la fecha de autor de un commit anterior (visto en `lnds/kimun` y `phoenixframework/phoenix`, un autor en cada uno) | la fecha de autor del commit más nuevo | El orden por fecha de libgit2 deja sin orden fijo los commits con la misma fecha de commit, así que km puede encontrar antes uno más antiguo. |
| Un elemento desconocido en un `--kind` separado por comas (`code,nope`) | `error: ...`, sale con 2 | `error: ...`, sale con 1 | kaikailang-org/ahu#45 |
