# CTRL+H to invoke search_history (interactive mode)
if status --is-interactive
    function _search_history_widget
        commandline -f suppress-autosuggestion
        search_history
        commandline -f repaint
    end

    bind \ch _search_history_widget
end
