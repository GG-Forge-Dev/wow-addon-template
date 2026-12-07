-- Textos en inglés, español y portugués. El idioma sale del cliente;
-- cualquier otro idioma usa el inglés.
local _, ns = ...

local locale = GetLocale()
-- 1 inglés, 2 español, 3 portugués.
ns.LANG = (locale == "esES" or locale == "esMX") and 2
    or (locale == "ptBR" or locale == "ptPT") and 3
    or 1

local TEXTS = {
    -- Inglés
    {
        DEVELOPED = "Developed by GG Forge",
        COPY = "Ctrl+C to copy, Escape to close",
        HELP = "/addontemplate: open or close the window. /addontemplate minimap: show or hide the minimap icon.",
        TIP = "Click: open or close the window.",
        MINIMAP_ON = "Minimap icon shown.",
        MINIMAP_OFF = "Minimap icon hidden. /addontemplate minimap brings it back.",
        HELLO = "Hello! Replace this window with what the addon shows.",
    },
    -- Español
    {
        DEVELOPED = "Desarrollado por GG Forge",
        COPY = "Ctrl+C para copiar, Escape para cerrar",
        HELP = "/addontemplate: abre o cierra la ventana. /addontemplate minimap: muestra u oculta el icono del minimapa.",
        TIP = "Clic: abre o cierra la ventana.",
        MINIMAP_ON = "Icono del minimapa visible.",
        MINIMAP_OFF = "Icono del minimapa oculto. /addontemplate minimap lo vuelve a mostrar.",
        HELLO = "¡Hola! Cambia esta ventana por lo que muestre el addon.",
    },
    -- Portugués
    {
        DEVELOPED = "Desenvolvido por GG Forge",
        COPY = "Ctrl+C para copiar, Escape para fechar",
        HELP = "/addontemplate: abre ou fecha a janela. /addontemplate minimap: mostra ou oculta o ícone do minimapa.",
        TIP = "Clique: abre ou fecha a janela.",
        MINIMAP_ON = "Ícone do minimapa visível.",
        MINIMAP_OFF = "Ícone do minimapa oculto. /addontemplate minimap o mostra de novo.",
        HELLO = "Olá! Troque esta janela pelo que o addon mostra.",
    },
}

ns.L = TEXTS[ns.LANG]
