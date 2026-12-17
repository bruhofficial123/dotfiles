source /usr/share/cachyos-fish-config/cachyos-config.fish

# overwrite greeting
# potentially disabling fastfetch
#function fish_greeting
#    # smth smth
#end

# Starship prompt ("pure" preset lives in ~/.config/starship.toml)
if status is-interactive; and type -q starship
    starship init fish | source
end
