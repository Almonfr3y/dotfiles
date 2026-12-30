// Ajustes de inicializacao do Firefox.
// Para desfazer: apague este arquivo e reinicie o Firefox.

// --- Restauracao de sessao: so carrega a aba quando voce clicar nela ---
user_pref("browser.sessionstore.restore_on_demand", true);
user_pref("browser.sessionstore.restore_pinned_tabs_on_demand", true);
user_pref("browser.sessionstore.restore_tabs_lazily", true);

// --- Pagina inicial / nova aba mais leve ---
user_pref("browser.startup.homepage.abouthome_cache.enabled", true);
user_pref("browser.newtabpage.activity-stream.feeds.section.topstories", false);
user_pref("browser.newtabpage.activity-stream.feeds.snippets", false);
user_pref("browser.newtabpage.activity-stream.feeds.weatherfeed", false);
user_pref("browser.newtabpage.activity-stream.showWeather", false);
user_pref("browser.newtabpage.activity-stream.discoverystream.enabled", false);
user_pref("browser.newtabpage.activity-stream.telemetry", false);
user_pref("browser.newtabpage.activity-stream.feeds.telemetry", false);
user_pref("extensions.pocket.enabled", false);

// --- Menos tarefas de rede/fundo na abertura (telemetria e experimentos) ---
user_pref("app.shield.optoutstudies.enabled", false);
user_pref("app.normandy.enabled", false);
user_pref("datareporting.healthreport.uploadEnabled", false);
user_pref("toolkit.telemetry.enabled", false);
user_pref("toolkit.telemetry.unified", false);
user_pref("toolkit.telemetry.archive.enabled", false);
user_pref("toolkit.telemetry.updatePing.enabled", false);
user_pref("toolkit.telemetry.shutdownPingSender.enabled", false);
user_pref("toolkit.telemetry.firstShutdownPing.enabled", false);
user_pref("toolkit.telemetry.newProfilePing.enabled", false);
user_pref("browser.ping-centre.telemetry", false);
user_pref("browser.discovery.enabled", false);

// --- Aceleracao de GPU (WebRender) ---
user_pref("gfx.webrender.all", true);
user_pref("media.ffmpeg.vaapi.enabled", true);

// --- Vidro nas abas e barra de endereco (chrome/userChrome.css) ---
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);

// --- Vidro no fundo da pagina inicial / nova aba (chrome/userContent.css) ---
user_pref("browser.tabs.allow_transparent_browser", true);
