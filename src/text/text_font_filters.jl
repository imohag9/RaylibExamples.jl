using RaylibWrapper
using Printf

# --- Global Constants ---
const SCREEN_WIDTH = 800
const SCREEN_HEIGHT = 450

#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    # Initialization
    #--------------------------------------------------------------------------------------
    InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "raylib [text] example - font filters")

    msg = "Loaded Font"

    # --- Load initial font ---
    font_path = joinpath(dirname(@__FILE__), "resources", "KAISG.ttf")
    # Load font with a high base size for better scaling quality
    initial_font = LoadFontEx(font_path, 96, C_NULL, 0)
    if !IsFontValid(initial_font)
        println("ERROR: Could not load font file at ", font_path)
        CloseWindow()
        return
    end
    
    # Use a Ref so we can replace the font object itself later
    font_ref = Ref(initial_font)
    
    # Generate mipmap levels for the font's texture atlas to enable trilinear filtering
    # This needs a pointer to the texture, which is part of the Font struct.
    GenTextureMipmaps(Ref(font_ref[].texture))

    fontSize = Cfloat(font_ref[].baseSize)
    fontPosition = Vector2(40.0f0, SCREEN_HEIGHT / 2.0f0 - 80.0f0)

    # Setup initial texture scaling filter
    SetTextureFilter(font_ref[].texture, TEXTURE_FILTER_POINT)
    currentFontFilter = 0  # 0: POINT, 1: BILINEAR, 2: TRILINEAR

    SetTargetFPS(60)
    #--------------------------------------------------------------------------------------

    # Main game loop
    while !WindowShouldClose()
        # Update
        #----------------------------------------------------------------------------------
        fontSize += GetMouseWheelMove() * 4.0f0

        # Choose font texture filter method
        if IsKeyPressed(KEY_ONE)
            SetTextureFilter(font_ref[].texture, TEXTURE_FILTER_POINT)
            currentFontFilter = 0
        elseif IsKeyPressed(KEY_TWO)
            SetTextureFilter(font_ref[].texture, TEXTURE_FILTER_BILINEAR)
            currentFontFilter = 1
        elseif IsKeyPressed(KEY_THREE)
            # NOTE: Trilinear filter is best appreciated in 3D, but can still smooth scaling in 2D
            SetTextureFilter(font_ref[].texture, TEXTURE_FILTER_TRILINEAR)
            currentFontFilter = 2
        end

        # Move text position
        if IsKeyDown(KEY_LEFT) fontPosition = Vector2(fontPosition.x - 10, fontPosition.y)
        elseif IsKeyDown(KEY_RIGHT) fontPosition = Vector2(fontPosition.x + 10, fontPosition.y)
        end

        # Handle dynamically loading a dropped TTF file
        if IsFileDropped()
            droppedFiles = LoadDroppedFiles()
            
            # We only process the first dropped file, if it's a .ttf
            # In Julia, paths are String, no need for pointer arithmetic
            if GetFileExtension(droppedFiles.paths[1]) == ".ttf"
                # Unload the old font before loading a new one to prevent memory leaks
                UnloadFont(font_ref[])
                
                # Load the new font. We use the current fontSize for the new base size.
                font_ref[] = LoadFontEx(droppedFiles.paths[1], round(Int, fontSize), C_NULL, 0)
                # Regenerate mipmaps for the new font's texture
                GenTextureMipmaps(Ref(font_ref[].texture))
                # Reapply the current filter setting to the new texture
                SetTextureFilter(font_ref[].texture, TextureFilter(currentFontFilter))
            end

            UnloadDroppedFiles(droppedFiles) # Unload the file path list
        end
        #----------------------------------------------------------------------------------

        # Draw
        #----------------------------------------------------------------------------------
        BeginDrawing()
            ClearBackground(RAYWHITE)
            
            # --- Draw instructions ---
            DrawText("Use mouse wheel to change font size", 20, 20, 10, GRAY)
            DrawText("Use KEY_RIGHT and KEY_LEFT to move text", 20, 40, 10, GRAY)
            DrawText("Use 1, 2, 3 to change texture filter", 20, 60, 10, GRAY)
            DrawText("Drop a new TTF font for dynamic loading", 20, 80, 10, DARKGRAY)

            # --- Draw the main text ---
            let font = font_ref[] # Use a local variable for easier access
                DrawTextEx(font, msg, fontPosition, fontSize, 0, BLACK)

                # --- Draw info panel at the bottom ---
                textSize = MeasureTextEx(font, msg, fontSize, 0)
                DrawRectangle(0, SCREEN_HEIGHT - 80, SCREEN_WIDTH, 80, LIGHTGRAY)
                DrawText(@sprintf("Font size: %.2f", fontSize), 20, SCREEN_HEIGHT - 50, 10, DARKGRAY)
                DrawText(@sprintf("Text size: [%.2f, %.2f]", textSize.x, textSize.y), 20, SCREEN_HEIGHT - 30, 10, DARKGRAY)
                DrawText("CURRENT TEXTURE FILTER:", 250, SCREEN_HEIGHT - 50, 20, GRAY)

                filter_text = if currentFontFilter == 0 "POINT"
                              elseif currentFontFilter == 1 "BILINEAR"
                              else "TRILINEAR" end
                DrawText(filter_text, 570, SCREEN_HEIGHT - 50, 20, BLACK)
            end

        EndDrawing()
        #----------------------------------------------------------------------------------
    end

    # De-Initialization
    #--------------------------------------------------------------------------------------
    UnloadFont(font_ref[])
    CloseWindow()
    #--------------------------------------------------------------------------------------
end

# Run the main function
main()