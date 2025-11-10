using RaylibWrapper
using Printf # Required for the @sprintf macro for formatted text

#------------------------------------------------------------------------------------
# Global Constants
#------------------------------------------------------------------------------------
const STAR_COUNT = 420
const screenWidth = 800
const screenHeight = 450

#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    # Initialization
    #--------------------------------------------------------------------------------------
    InitWindow(screenWidth, screenHeight, "raylib [shapes] example - starfield effect")
    
    bgColor = ColorLerp(DARKBLUE, BLACK, 0.69f0)
    
    # Speed at which we fly forward (mutable local variable)
    speed = 10.0f0 / 9.0f0
    
    # We're either drawing lines or circles
    drawLines = true
    
    # Setup the stars with a random position
    # An array comprehension is an idiomatic way to initialize this in Julia.
    stars = [Vector3(GetRandomValue(-screenWidth ÷ 2, screenWidth ÷ 2),
                     GetRandomValue(-screenHeight ÷ 2, screenHeight ÷ 2),
                     1.0f0) for _ in 1:STAR_COUNT]
                     
    starsScreenPos = Vector{Vector2}(undef, STAR_COUNT)

    SetTargetFPS(60)
    #--------------------------------------------------------------------------------------

    # Main game loop
    while !WindowShouldClose()    # Detect window close button or ESC key
        # Update
        #----------------------------------------------------------------------------------
        # Change speed based on mouse wheel
        mouseMove = GetMouseWheelMove()
        if mouseMove != 0
            speed += 2.0f0 * mouseMove / 9.0f0
        end
        speed = clamp(speed, 0.1f0, 2.0f0)
        
        # Toggle lines / points with space bar
        if IsKeyPressed(KEY_SPACE)
            drawLines = !drawLines
        end
        
        dt = GetFrameTime()

        # Julia arrays are 1-based, so we loop from 1 to STAR_COUNT
        for i in 1:STAR_COUNT
            # Update star's Z position (depth)
            stars[i].z -= dt * speed
            
            # Calculate the screen position using perspective projection
            starsScreenPos[i] = Vector2(screenWidth * 0.5f0 + stars[i].x / stars[i].z,
                                        screenHeight * 0.5f0 + stars[i].y / stars[i].z)
            
            # If the star is behind the camera or offscreen, reset it
            if (stars[i].z < 0.0f0) || (starsScreenPos[i].x < 0) || (starsScreenPos[i].y < 0.0f0) ||
               (starsScreenPos[i].x > screenWidth) || (starsScreenPos[i].y > screenHeight)
                
                stars[i] = Vector3(GetRandomValue(-screenWidth ÷ 2, screenWidth ÷ 2),
                                   GetRandomValue(-screenHeight ÷ 2, screenHeight ÷ 2),
                                   1.0f0)
            end
        end
        #----------------------------------------------------------------------------------

        # Draw
        #----------------------------------------------------------------------------------
        BeginDrawing()
            ClearBackground(bgColor)
            
            for i in 1:STAR_COUNT
                if drawLines
                    # Calculate the position of the star a moment ago to draw a trail
                    # Clamp the previous z-position to avoid division by zero or negative numbers
                    prev_z = clamp(stars[i].z + 1.0f0 / 32.0f0, 0.0f0, 1.0f0)
                    
                    if (prev_z - stars[i].z) > 1e-3
                        # Calculate the screen position of the old point
                        startPos = Vector2(screenWidth * 0.5f0 + stars[i].x / prev_z,
                                          screenHeight * 0.5f0 + stars[i].y / prev_z)
                        
                        # Draw a line connecting the old point to the current point
                        DrawLineV(startPos, starsScreenPos[i], RAYWHITE)
                    end
                else 
                    # The original C code has a confusing Lerp call. The likely intent is to
                    # remap the Z value (depth) to a radius. As Z goes from 1 (far) to 0 (near),
                    # the radius should go from small to large. `Remap` is perfect for this.
                    radius = Remap(stars[i].z, 1.0f0, 0.0f0, 1.0f0, 4.0f0)
                    
                    # Draw the circle
                    DrawCircleV(starsScreenPos[i], radius, RAYWHITE)
                end
            end
            
            # Draw UI text using @sprintf for C-style formatting
            DrawText(@sprintf("[MOUSE WHEEL] Current Speed: %.0f", 9.0f0 * speed / 2.0f0), 10, 40, 20, RAYWHITE)
            mode_text = drawLines ? "Lines" : "Circles"
            DrawText("[SPACE] Current draw mode: $mode_text", 10, 70, 20, RAYWHITE)
            
            DrawFPS(10, 10)
            
        EndDrawing()
        #----------------------------------------------------------------------------------
    end

    # De-Initialization
    #--------------------------------------------------------------------------------------
    CloseWindow()          # Close window and OpenGL context
    #--------------------------------------------------------------------------------------
end

# Run the main function
main()