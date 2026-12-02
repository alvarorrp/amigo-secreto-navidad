# Amigo Secreto Navideño 🎄

App web para jugar al amigo secreto online. Cada participante entra desde su celular con su **usuario navideño**, que funciona como su contraseña. Ahí ve el árbol con todos los participantes, arma su **lista de deseos** y descubre a su amigo secreto con una revelación animada. Al descubrirlo, también ve la lista de deseos de esa persona.

El sorteo se hace **dentro de la base de datos**, así que nadie, ni siquiera el organizador, puede ver quién le tocó a quién. Además:
- nadie se toca a sí mismo,
- nadie recibe dos regalos,
- se respetan las reglas que pongas (parejas que no deben tocarse, o que A y B no se toquen entre sí).

## Herramientas (todas gratis)

| Para qué | Herramienta | Plan |
|---|---|---|
| Base de datos y API | [Supabase](https://supabase.com) | Free (500 MB, sobra) |
| Código | [GitHub](https://github.com) | Free |
| Publicar la web | [GitHub Pages](https://pages.github.com) **o** [Vercel](https://vercel.com) | Free |

## Archivos

```
index.html            ← toda la app (HTML + CSS + JS)
avatars.js            ← los 12 personajes navideños animados
config.js             ← aquí pegas la URL y la llave pública de Supabase
supabase/schema.sql   ← tablas y funciones seguras de la base de datos (en español)
```

> **¿Ya habías ejecutado `schema.sql` antes?** Vuelve a pegarlo y ejecutarlo completo en el SQL Editor. Es seguro: no borra datos, solo agrega la columna de personaje y las funciones nuevas.

## Paso 1 · Probar en modo demo (2 minutos)

Abre `index.html` en tu navegador. Si `config.js` está vacío, la app funciona en **modo demo**: todo se guarda solo en ese navegador. Sirve para ver cómo se juega antes de publicarla.

## Paso 2 · Crear la base de datos en Supabase

1. Entra a supabase.com, crea una cuenta y un **New project** (elige la región más cercana, por ejemplo São Paulo).
2. En **Data access**: deja activado **Enable Data API**, desactivado **Grant API access to new tables automatically** y activado **Enable RLS on new tables automatically**.
3. Ve a **SQL Editor → New query**, pega todo el contenido de `supabase/schema.sql` y presiona **Run**. Puedes volver a ejecutarlo cuando actualices la app: no borra datos.
4. Copia dos datos:
   - **Project URL**: botón **Connect** de arriba o **Settings → Data API** (algo como `https://abcd1234.supabase.co`).
   - **Llave pública**: **Settings → API Keys**, la **publishable** (`sb_publishable_…`). En proyectos antiguos, la **anon public**.
5. Pégalos en `config.js`:
   ```js
   window.APP_CONFIG = {
     SUPABASE_URL: "https://abcd1234.supabase.co",
     SUPABASE_ANON_KEY: "sb_publishable_..."
   };
   ```
   La llave publishable puede ser pública. Las tablas están cerradas y solo responden a las funciones del juego, que validan el PIN o el usuario. **Nunca** pegues la llave **secret** ni la **service_role**.
6. No necesitas nada en **Integrations** (GitHub/Vercel) de Supabase.

## Paso 3 · Publicar

### Opción A: GitHub Pages
1. Crea un repositorio nuevo en GitHub (por ejemplo `amigo-secreto`) y sube los archivos (`index.html`, `avatars.js`, `config.js` y la carpeta `supabase`) (puedes arrastrarlos con **Add file → Upload files**).
2. Ve a **Settings → Pages → Source: Deploy from a branch → main / (root)** y guarda.
3. En un minuto tendrás tu link: `https://TU-USUARIO.github.io/amigo-secreto/`

### Opción B: Vercel
1. Sube los archivos a un repo de GitHub (como en la opción A).
2. En vercel.com, entra con tu cuenta de GitHub y elige **Add New → Project**, importa el repo y presiona **Deploy** (no necesitas configurar nada, es un sitio estático).
3. Tu link será algo como `https://amigo-secreto.vercel.app`

## Cómo se juega

1. **Organizador:** abre la web, elige **Organizar un juego**, ponle un nombre y un PIN.
2. Agrega a los participantes (inclúyete si también juegas). Cada uno recibe un **usuario navideño** automático, como "Reno Saltarín 47". Puedes cambiarlo con **Cambiar**.
3. En **Reglas** elige el **monto** (S/, US$ o €), la **fecha** del intercambio en el calendario (la hora es opcional) y las parejas que no deben tocarse.
4. Envía a cada uno su invitación con el botón **WhatsApp**. El mensaje incluye el link y su usuario.
5. Al entrar, cada participante ve una **invitación animada** con el nombre del equipo, el calendario con la fecha, la etiqueta con el monto y una cuenta regresiva en vivo. Luego elige su **personaje** (Copo, Canela, Témpano, Nieves, Polo, Michi, Zuri, Elfi, Jengi, Lulo, Toby o Dino), ve **"¡Hola, Alvaro!"** con el árbol y escribe su lista de deseos. Para cambiar de personaje, toca su imagen junto al saludo.
6. Cuando estén todos, presiona **¡Sortear!**.
7. Cada uno toca **Descubrir a mi amigo secreto** y ve la revelación: cuenta regresiva, la caja que se sacude, fuegos artificiales, el nombre en dorado y su lista de deseos.
8. En tu panel verás quién ya descubrió a su amigo, con una luz por persona en la guirnalda.

> Después de descubrirlo, cada participante tiene la pestaña **Mi amigo secreto**, con su personaje, su nombre y su lista de deseos siempre actualizada. Al recargar la página, la pestaña aparece oculta; con **Mostrar** se ve, para que nadie la vea de reojo.
>
> Cada deseo puede llevar **hasta 3 links** de distintas tiendas como referencia: pega el link y toca **Añadir** (o Enter) para sumar otro. Si el link se pega sin `https://`, la app lo agrega sola; los links que no sean http o https se rechazan.
>
> El personaje que eligió cada participante camina junto al árbol, salta, gira, mira a los lados y dice frases. Al tocarlo, reacciona.

## La base de datos por dentro

| Tabla | Qué guarda |
|---|---|
| `juegos` | Cada amigo secreto: código, título, PIN cifrado, presupuesto, fecha, reglas y cuándo se sorteó |
| `participantes` | Nombre, usuario navideño, personaje, a quién le regala (`le_regala_a`) y cuándo lo descubrió |
| `deseos` | Cada regalo que pide un participante (hasta 5), con su `texto` y `posicion` |
| `deseos_links` | Links de referencia de cada deseo (hasta 3 tiendas por deseo): `url` y `tienda` (ej. `falabella.com.pe`) |
| `intentos_fallidos` | Usuarios mal escritos, para frenar intentos masivos |

Funciones que usa la app: `crear_juego`, `ver_juego`, `guardar_juego`, `sortear`, `reiniciar_sorteo` (organizador, con PIN) e `ingresar`, `guardar_deseos`, `elegir_personaje`, `descubrir` (participantes, con su usuario). `normalizar_usuario`, `validar_organizador` y `lista_deseos` son internas y no se pueden llamar desde fuera.

Para ver todos los deseos y links de un juego en el SQL Editor (cambia `ABC123` por tu código):

```sql
select p.nombre, d.posicion, d.texto as deseo, l.tienda, l.url
from participantes p
join deseos d on d.participante_id = p.id
left join deseos_links l on l.deseo_id = d.id
where p.codigo_juego = 'ABC123'
order by p.nombre, d.posicion, l.posicion;
```

> Tip: en **Table Editor** puedes mirar los datos, pero no edites a mano la columna `le_regala_a`: es el resultado secreto del sorteo.

## Navegación

- **Inicio** es el link base, sin `?g=`. Ahí puedes crear un juego, entrar con un código o volver a **tus juegos en este dispositivo**: el navegador recuerda los juegos que organizaste o en los que participaste.
- Desde cualquier pantalla hay un botón **Inicio**. En la pantalla del PIN, **← Volver** te lleva al ingreso de participantes.
- Los participantes solo necesitan su link (`…/?g=CÓDIGO`); el navegador recuerda su sesión.

## Celulares y tablets

La app está pensada primero para celular y se probó en 17 tamaños de pantalla: plegables (280 px), iPhone SE, Android chicos y grandes, iPhone 14 y Pro Max, iPad vertical y horizontal, celulares en horizontal y con el teclado abierto.
- Respeta el notch y la barra inferior del iPhone.
- En horizontal cambia a dos columnas.
- En celular, las tarjetas de participantes se compactan con botones de íconos.
- Cuando el árbol tiene muchos nombres, el botón **Ver árbol** lo abre a pantalla completa.
- Para evitar borrados accidentales, quitar a alguien pide un segundo toque de confirmación.
- Tip: en el celular, usa **Compartir → Agregar a pantalla de inicio** para abrirla como una app.

## Sobre la privacidad

- El organizador ve los usuarios navideños de todos, porque tiene que enviarlos. Si entrara con el usuario de otra persona, vería a quién le tocó. Es igual que en el sorteo con papelitos: confía en que no lo hará.
- Si alguien escribe mal un usuario varias veces, la app espera unos segundos antes de dejarlo intentar otra vez. Si en 10 minutos hay más de 40 intentos fallidos, bloquea el juego un rato.
- Los nombres de usuario no distinguen mayúsculas ni tildes: "reno saltarin 47" funciona igual que "Reno Saltarín 47".
