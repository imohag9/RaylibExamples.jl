using RaylibWrapper

const MAX_FRAME_DELAY = 20
const MIN_FRAME_DELAY = 1
const screenWidth = 800
const screenHeight = 450
#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    # Initialization
    #--------------------------------------------------------------------------------------


    InitWindow(screenWidth, screenHeight, "raylib [textures] example - gif player")

    # To get the animation frame count, we pass a reference to a Cint.
    animFrames = Ref{Cint}(0)

    # Load all GIF animation frames into a single Image
    # NOTE: GIF data is always loaded as RGBA (32bit) by default
    # NOTE: Frames are appended one after another in image.data memory
    imScarfyAnim = LoadImageAnim(joinpath(dirname(@__FILE__), "resources", "scarfy_run.gif"), animFrames)

    # Load texture from image
    # NOTE: We will update this texture when required with next frame data
    texScarfyAnim = LoadTextureFromImage(imScarfyAnim)

    # `animFrames` is a Ref, get its value with `[]`
    totalAnimFrames = animFrames[]

    nextFrameDataOffset = 0  # Current byte offset to next frame in image.data

    currentAnimFrame = 0     # Current animation frame to load and draw (0-based)
    frameDelay = 8           # Frame delay to switch between animation frames
    frameCounter = 0         # General frames counter

    SetTargetFPS(60)
    #--------------------------------------------------------------------------------------

    # Main game loop
    while !WindowShouldClose()    # Detect window close button or ESC key
        # Update
        #----------------------------------------------------------------------------------
        frameCounter += 1
        if frameCounter >= frameDelay
            # Move to next frame
            currentAnimFrame += 1
            if currentAnimFrame >= totalAnimFrames
                currentAnimFrame = 0 # Loop back to the first frame
            end

            # Get memory offset position for next frame data in imScarfyAnim.data
            # Each pixel is 4 bytes (RGBA)
            frame_size_in_bytes = imScarfyAnim.width * imScarfyAnim.height * 4
            nextFrameDataOffset = frame_size_in_bytes * currentAnimFrame

            # Update GPU texture data with next frame image data
            # We get the base pointer and add the offset to get the pointer to the current frame
            frameDataPtr = Ptr{Cvoid}(imScarfyAnim.data + nextFrameDataOffset)
            UpdateTexture(texScarfyAnim, frameDataPtr)

            frameCounter = 0
        end

        # Control frames delay
        if IsKeyPressed(KEY_RIGHT)
            frameDelay += 1
        elseif IsKeyPressed(KEY_LEFT)
            frameDelay -= 1
        end

        # Clamp the frame delay value
        frameDelay = clamp(frameDelay, MIN_FRAME_DELAY, MAX_FRAME_DELAY)
        #----------------------------------------------------------------------------------

        # Draw
        #----------------------------------------------------------------------------------
        BeginDrawing()

        ClearBackground(RAYWHITE)

        # Use Julia's string interpolation for formatting text
        DrawText("TOTAL GIF FRAMES:  $(lpad(totalAnimFrames, 2, '0'))", 50, 30, 20, LIGHTGRAY)
        DrawText("CURRENT FRAME: $(lpad(currentAnimFrame, 2, '0'))", 50, 60, 20, GRAY)
        DrawText("CURRENT FRAME IMAGE.DATA OFFSET: $(lpad(nextFrameDataOffset, 2, '0'))", 50, 90, 20, GRAY)

        DrawText("FRAMES DELAY: ", 100, 305, 10, DARKGRAY)
        DrawText("$(lpad(frameDelay, 2, '0')) frames", 620, 305, 10, DARKGRAY)
        DrawText("PRESS RIGHT/LEFT KEYS to CHANGE SPEED!", 290, 350, 10, DARKGRAY)

        # Draw the frame delay indicator bar
        # Julia loops are inclusive, so we go from 0 to MAX_FRAME_DELAY - 1
        for i in 0:(MAX_FRAME_DELAY-1)
            if i < frameDelay
                DrawRectangle(190 + 21 * i, 300, 20, 20, RED)
            end
            DrawRectangleLines(190 + 21 * i, 300, 20, 20, MAROON)
        end

        # Center the texture on the screen
        texture_x = GetScreenWidth() ÷ 2 - texScarfyAnim.width ÷ 2
        DrawTexture(texScarfyAnim, texture_x, 140, WHITE)

        DrawText("(c) Scarfy sprite by Eiden Marsal", screenWidth - 200, screenHeight - 20, 10, GRAY)

        EndDrawing()
        #----------------------------------------------------------------------------------
    end

    # De-Initialization
    #--------------------------------------------------------------------------------------
    UnloadTexture(texScarfyAnim)   # Unload texture
    UnloadImage(imScarfyAnim)      # Unload image (contains all frames)

    CloseWindow()                  # Close window and OpenGL context
    #--------------------------------------------------------------------------------------
end

# Run the main function
main()