using RaylibWrapper

const MOUSE_SCALE_MARK_SIZE = 12
    const screenWidth = 800
    const screenHeight = 450
#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    # Initialization
    #--------------------------------------------------------------------------------------


    InitWindow(screenWidth, screenHeight, "raylib [shapes] example - rectangle scaling")

    # Rectangle is a mutable struct, so we can modify its fields directly.
    rec = Rectangle(100, 100, 200, 80)

    mousePosition = Vector2(0, 0)

    mouseScaleReady = false
    mouseScaleMode = false

    SetTargetFPS(60)
    #--------------------------------------------------------------------------------------

    # Main game loop
    while !WindowShouldClose()    # Detect window close button or ESC key
        # Update
        #----------------------------------------------------------------------------------
        mousePosition = GetMousePosition()

        # Define the small scaling rectangle at the bottom-right of the main rectangle
        scaleHandleRec = Rectangle(rec.x + rec.width - MOUSE_SCALE_MARK_SIZE,
                                   rec.y + rec.height - MOUSE_SCALE_MARK_SIZE,
                                   MOUSE_SCALE_MARK_SIZE,
                                   MOUSE_SCALE_MARK_SIZE)

        # Check if the mouse is hovering over the scale handle
        if CheckCollisionPointRec(mousePosition, scaleHandleRec)
            mouseScaleReady = true
            if IsMouseButtonPressed(MOUSE_BUTTON_LEFT)
                mouseScaleMode = true
            end
        else
            mouseScaleReady = false
        end

        if mouseScaleMode
            mouseScaleReady = true

            # Update the rectangle's width and height based on the mouse position
            rec.width = mousePosition.x - rec.x
            rec.height = mousePosition.y - rec.y

            # Enforce a minimum size for the rectangle
            if rec.width < MOUSE_SCALE_MARK_SIZE
                rec.width = MOUSE_SCALE_MARK_SIZE
            end
            if rec.height < MOUSE_SCALE_MARK_SIZE
                rec.height = MOUSE_SCALE_MARK_SIZE
            end

            # Enforce a maximum size so it doesn't go off-screen
            # Using Julia's clamp function for concise boundary checking
            rec.width = clamp(rec.width, 0, GetScreenWidth() - rec.x)
            rec.height = clamp(rec.height, 0, GetScreenHeight() - rec.y)

            if IsMouseButtonReleased(MOUSE_BUTTON_LEFT)
                mouseScaleMode = false
            end
        end
        #----------------------------------------------------------------------------------

        # Draw
        #----------------------------------------------------------------------------------
        BeginDrawing()

            ClearBackground(RAYWHITE)

            DrawText("Scale rectangle dragging from bottom-right corner!", 10, 10, 20, GRAY)

            # Draw the main rectangle with transparency
            DrawRectangleRec(rec, Fade(GREEN, 0.5f0))

            # If the mouse is ready to scale, draw highlights
            if mouseScaleReady
                DrawRectangleLinesEx(rec, 1, RED)
                
                # Define the three points of the corner triangle
                p1 = Vector2(rec.x + rec.width - MOUSE_SCALE_MARK_SIZE, rec.y + rec.height)
                p2 = Vector2(rec.x + rec.width, rec.y + rec.height)
                p3 = Vector2(rec.x + rec.width, rec.y + rec.height - MOUSE_SCALE_MARK_SIZE)
                
                DrawTriangle(p1, p2, p3, RED)
            end

        EndDrawing()
        #----------------------------------------------------------------------------------
    end

    # De-Initialization
    #--------------------------------------------------------------------------------------
    CloseWindow()
    #--------------------------------------------------------------------------------------
end

# Run the main function
main()