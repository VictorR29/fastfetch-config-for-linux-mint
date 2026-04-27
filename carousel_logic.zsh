# Fastfetch Carousel Pro Logic
# Shuffle-Bag Mode: Ensures all images are shown before any repeats (Music Player Style)

ff_carousel() {
    local logos_dir="$HOME/.config/fastfetch/logos"
    local current_logo="$logos_dir/current_logo"
    local pool_file="$logos_dir/.shuffle_pool"

    if [[ -d "$logos_dir" ]]; then
        # 1. Get current list of images
        local all_logos=()
        while IFS= read -r file; do
            all_logos+=("$file")
        done < <(find "$logos_dir" -maxdepth 1 -type f ! -name "current_logo" ! -name ".counter.txt" ! -name ".shuffle_pool" -printf "%f\n")
        
        if [[ ${#all_logos[@]} -eq 0 ]]; then
            command fastfetch
            return
        fi

        # 2. Manage the Shuffle Pool
        # If pool is empty or doesn't exist, refill it and shuffle
        if [[ ! -s "$pool_file" ]]; then
            # Generate a fresh shuffled list of files
            find "$logos_dir" -maxdepth 1 -type f ! -name "current_logo" ! -name ".counter.txt" ! -name ".shuffle_pool" -printf "%f\n" | shuf > "$pool_file"
        fi

        # 3. Pick the next image from the pool
        local selected_logo
        selected_logo=$(head -n 1 "$pool_file")
        
        # Remove the used image from the pool
        sed -i '1d' "$pool_file"
        
        local selected_logo_path="$logos_dir/$selected_logo"
        
        # 4. Update the symlink
        ln -snf "$selected_logo_path" "$current_logo"
        
        # 5. Execute fastfetch
        command fastfetch --logo-type kitty-direct --logo "$selected_logo_path"
    else
        command fastfetch
    fi
}
