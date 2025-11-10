using RaylibWrapper

const MAX_COLORS_COUNT = 23          # Number of colors available
    const screenWidth = 800
    const screenHeight = 450
#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    # Initialization
    #--------------------------------------------------------------------------------------


    InitWindow(screenWidth, screenHeight, "raylib [textures] example - mouse painting")

    # Colors to choose from (using predefined constants from RaylibWrapper.jl)
    colors = Color[
        RAYWHITE, YELLOW, GOLD, ORANGE, PINK, RED, MAROON, GREEN, LIME, DARKGREEN,
        SKYBLUE, BLUE, DARKBLUE, PURPLE, VIOLET, DARKPURPLE, BEIGE, BROWN, DARKBROWN,
        LIGHTGRAY, GRAY, DARKGRAY, BLACK
    ]

    # Define colorsRecs data (for every rectangle)
    # Julia arrays are 1-based, so we create a vector of Rectangles
    colorsRecs = Vector{Rectangle}(undef, MAX_COLORS_COUNT)

    for i in 1:MAX_COLORS_COUNT
        # Adjusting the formula for 1-based indexing (i-1)
        x_pos = 10.0f0 + 30.0f0 * (i - 1) + 2.0f0 * (i - 1)
        colorsRecs[i] = Rectangle(x_pos, 10.0f0, 30.0f0, 30.0f0)
    end

    # Julia is 1-indexed, so the first color is at index 1
    colorSelected = 1
    colorSelectedPrev = colorSelected
    colorMouseHover = 0  # 0 indicates no hover
    brushSize = 20.0f0
    mouseWasPressed = false

    btnSaveRec = Rectangle(750, 10, 40, 30)
    btnSaveMouseHover = false
    showSaveMessage = false
    saveMessageCounter = 0

    # Create a RenderTexture2D to use as a canvas
    target = LoadRenderTexture(screenWidth, screenHeight)

    # Clear render texture before entering the game loop
    BeginTextureMode(target)
    ClearBackground(colors[1]) # Background color is RAYWHITE at index 1
    EndTextureMode()

    SetTargetFPS(120)              # Set our game to run at 120 frames-per-second
    #--------------------------------------------------------------------------------------

    # Main game loop
    while !WindowShouldClose()    # Detect window close button or ESC key
        # Update
        #----------------------------------------------------------------------------------
        mousePos = GetMousePosition()

        # Move between colors with keys
        if IsKeyPressed(KEY_RIGHT)
            colorSelected += 1
        elseif IsKeyPressed(KEY_LEFT)
            colorSelected -= 1
        end

        # Clamp the selection to the valid 1-based index range
        colorSelected = clamp(colorSelected, 1, MAX_COLORS_COUNT)

        # Choose color with mouse
        colorMouseHover = 0 # Reset hover state
        for i in 1:MAX_COLORS_COUNT
            if CheckCollisionPointRec(mousePos, colorsRecs[i])
                colorMouseHover = i
                break
            end
        end

        if (colorMouseHover > 0) && IsMouseButtonPressed(MOUSE_BUTTON_LEFT)
            colorSelected = colorMouseHover
            colorSelectedPrev = colorSelected
        end

        # Change brush size
        brushSize += GetMouseWheelMove() * 5
        brushSize = clamp(brushSize, 2.0f0, 50.0f0)

        if IsKeyPressed(KEY_C)
            # Clear render texture to background color
            BeginTextureMode(target)
            ClearBackground(colors[1])
            EndTextureMode()
        end

        if IsMouseButtonDown(MOUSE_BUTTON_LEFT) || (GetGestureDetected() == GESTURE_DRAG)
            # Paint circle into render texture, but only below the top panel
            if mousePos.y > 50
                BeginTextureMode(target)
                DrawCircle(round(Int, mousePos.x), round(Int, mousePos.y), brushSize, colors[colorSelected])
                EndTextureMode()
            end
        end

        if IsMouseButtonDown(MOUSE_BUTTON_RIGHT)
            if !mouseWasPressed
                colorSelectedPrev = colorSelected
                colorSelected = 1 # Eraser color (RAYWHITE)
            end
            mouseWasPressed = true

            # Erase circle from render texture
            if mousePos.y > 50
                BeginTextureMode(target)
                DrawCircle(round(Int, mousePos.x), round(Int, mousePos.y), brushSize, colors[1])
                EndTextureMode()
            end
        elseif IsMouseButtonReleased(MOUSE_BUTTON_RIGHT) && mouseWasPressed
            colorSelected = colorSelectedPrev
            mouseWasPressed = false
        end

        # Check mouse hover save button
        btnSaveMouseHover = CheckCollisionPointRec(mousePos, btnSaveRec)

        # Image saving logic
        if (btnSaveMouseHover && IsMouseButtonReleased(MOUSE_BUTTON_LEFT)) || IsKeyPressed(KEY_S)
            image = LoadImageFromTexture(target.texture)
            imagePtr = pointer_from_objref(image)
            ImageFlipVertical(imagePtr) # Pass by reference for mutation
            ExportImage(image, "my_amazing_texture_painting.png")
            UnloadImage(image)
            showSaveMessage = true
        end

        if showSaveMessage
            # On saving, show a full screen message for 2 seconds (120 fps * 2)
            saveMessageCounter += 1
            if saveMessageCounter > 240
                showSaveMessage = false
                saveMessageCounter = 0
            end
        end
        #----------------------------------------------------------------------------------

        # Draw
        #----------------------------------------------------------------------------------
        BeginDrawing()
            ClearBackground(RAYWHITE)

            # NOTE: Render texture must be y-flipped due to default OpenGL coordinates (left-bottom)
            srcRect = Rectangle(0, 0, Cfloat(target.texture.width), -Cfloat(target.texture.height))
            destPos = Vector2(0, 0)
            DrawTextureRec(target.texture, srcRect, destPos, WHITE)

            # Draw drawing circle for reference
            if mousePos.y > 50
                if IsMouseButtonDown(MOUSE_BUTTON_RIGHT)
                    DrawCircleLines(round(Int, mousePos.x), round(Int, mousePos.y), brushSize, GRAY)
                else
                    DrawCircle(GetMouseX(), GetMouseY(), brushSize, colors[colorSelected])
                end
            end

            # Draw top panel
            DrawRectangle(0, 0, GetScreenWidth(), 50, RAYWHITE)
            DrawLine(0, 50, GetScreenWidth(), 50, LIGHTGRAY)

            # Draw color selection rectangles
            for i in 1:MAX_COLORS_COUNT
                DrawRectangleRec(colorsRecs[i], colors[i])
            end
            DrawRectangleLines(10, 10, 30, 30, LIGHTGRAY)

            if colorMouseHover > 0
                DrawRectangleRec(colorsRecs[colorMouseHover], Fade(WHITE, 0.6f0))
            end

            # Draw selection highlight
            selectionRect = Rectangle(
                colorsRecs[colorSelected].x - 2,
                colorsRecs[colorSelected].y - 2,
                colorsRecs[colorSelected].width + 4,
                colorsRecs[colorSelected].height + 4
            )
            DrawRectangleLinesEx(selectionRect, 2, BLACK)

            # Draw save image button
            DrawRectangleLinesEx(btnSaveRec, 2, btnSaveMouseHover ? RED : BLACK)
            DrawText("SAVE!", 755, 20, 10, btnSaveMouseHover ? RED : BLACK)

            # Draw save image message
            if showSaveMessage
                DrawRectangle(0, 0, GetScreenWidth(), GetScreenHeight(), Fade(RAYWHITE, 0.8f0))
                DrawRectangle(0, 150, GetScreenWidth(), 80, BLACK)
                DrawText("IMAGE SAVED!", 150, 180, 20, RAYWHITE)
            end

        EndDrawing()
        #----------------------------------------------------------------------------------
    end

    # De-Initialization
    #--------------------------------------------------------------------------------------
    UnloadRenderTexture(target)    # Unload render texture

    CloseWindow()                  # Close window and OpenGL context
    #--------------------------------------------------------------------------------------
end

# Run the main function
main()