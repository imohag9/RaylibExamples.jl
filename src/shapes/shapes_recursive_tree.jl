using RaylibWrapper
using Printf # For @sprintf macro
#TODO
#----------------------------------------------------------------------------------
# Types and Structures Definition
#----------------------------------------------------------------------------------
struct Branch
    start::Vector2
    endpoint::Vector2 # Renamed from 'end' to avoid conflict with Julia keyword
    angle::Cfloat
    length::Cfloat
end

    const screenWidth = 800
    const screenHeight = 450
    
#------------------------------------------------------------------------------------
# Custom GUI Implementation (to replace missing raygui functions)
#------------------------------------------------------------------------------------

"""
A simple slider control implemented with basic Raylib functions.
Modifies the value passed in `value_ref` based on mouse interaction.
"""
function do_slider_bar(rect::Rectangle, text_left::String, text_right::String, value_ref::Ref{Cfloat}, min_val::Real, max_val::Real)
    value = value_ref[]
    range = max_val - min_val

    # Check for mouse interaction
    mouse_pos = GetMousePosition()
    if CheckCollisionPointRec(mouse_pos, rect) && IsMouseButtonDown(MOUSE_BUTTON_LEFT)
        # Get new value based on mouse position
        new_value = (mouse_pos.x - rect.x) / rect.width * range + min_val
        value = clamp(Cfloat(new_value), Cfloat(min_val), Cfloat(max_val))
        value_ref[] = value # Update the original variable
    end

    # Draw the slider
    DrawRectangleRec(rect, Fade(LIGHTGRAY, 0.3f0)) # Background bar
    knob_width = 10
    knob_pos_x = rect.x + ((value - min_val) / range) * (rect.width - knob_width)
    DrawRectangle(round(Int, knob_pos_x), round(Int, rect.y), knob_width, round(Int, rect.height), MAROON)

    # Draw text
    DrawText(text_left, round(Int, rect.x - 50), round(Int, rect.y + 5), 10, DARKGRAY)
    DrawText(text_right, round(Int, rect.x + rect.width + 10), round(Int, rect.y + 5), 10, DARKGRAY)
end

"""
A simple checkbox control implemented with basic Raylib functions.
Toggles the boolean value passed in `checked_ref`.
"""
function do_check_box(rect::Rectangle, text::String, checked_ref::Ref{Bool})
    is_checked = checked_ref[]
    
    # Check for mouse interaction
    if CheckCollisionPointRec(GetMousePosition(), rect) && IsMouseButtonPressed(MOUSE_BUTTON_LEFT)
        is_checked = !is_checked
        checked_ref[] = is_checked # Update the original variable
    end

    # Draw the checkbox
    DrawRectangleLinesEx(rect, 1, DARKGRAY)
    if is_checked
        DrawRectangle(round(Int, rect.x), round(Int, rect.y), round(Int, rect.width), round(Int, rect.height), DARKGRAY)
    end

    # Draw text
    DrawText(text, round(Int, rect.x + rect.width + 10), round(Int, rect.y + 5), 10, DARKGRAY)
end

#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    # Initialization
    #--------------------------------------------------------------------------------------


    InitWindow(screenWidth, screenHeight, "raylib [shapes] example - recursive tree")

    # Use Refs for mutable values that will be modified by the GUI
    start_pos = Vector2((screenWidth / 2.0f0) - 125.0f0, Cfloat(screenHeight))
    angle = Ref(40.0f0)
    thick = Ref(1.0f0)
    treeDepth = Ref(10.0f0)
    branchDecay = Ref(0.66f0)
    len = Ref(120.0f0) # Renamed from 'length'
    bezier = Ref(false)

    SetTargetFPS(60)
    #--------------------------------------------------------------------------------------

    # Main game loop
    while !WindowShouldClose()
        # Update
        #----------------------------------------------------------------------------------
        # Generate the tree structure iteratively in each frame
        theta = angle[] * DEG2RAD
        maxBranches = 2^floor(Int, treeDepth[])
        
        # Using a dynamic Vector is more idiomatic in Julia
        branches = Branch[]
        
        # Create the root branch
        initialEnd = Vector2(start_pos.x, start_pos.y - len[])
        push!(branches, Branch(start_pos, initialEnd, 0.0f0, len[]))
        
        # Iteratively generate child branches (breadth-first)
        i = 1
        while i <= length(branches)
            branch = branches[i]
            
            # Stop branching if length is too small
            if branch.length < 2
                i += 1
                continue
            end
            
            nextLength = branch.length * branchDecay[]
            
            # Check if we can add more branches
            if length(branches) < maxBranches && nextLength >= 2
                branchStart = branch.endpoint
                
                # Left child branch
                angle1 = branch.angle + theta
                branchEnd1 = Vector2(branchStart.x + nextLength * sin(angle1), branchStart.y - nextLength * cos(angle1))
                push!(branches, Branch(branchStart, branchEnd1, angle1, nextLength))
                
                # Right child branch
                angle2 = branch.angle - theta
                branchEnd2 = Vector2(branchStart.x + nextLength * sin(angle2), branchStart.y - nextLength * cos(angle2))
                push!(branches, Branch(branchStart, branchEnd2, angle2, nextLength))
            end
            i += 1
        end
        #----------------------------------------------------------------------------------

        # Draw
        #----------------------------------------------------------------------------------
        BeginDrawing()
            ClearBackground(RAYWHITE)

            # Draw all the generated branches
            for branch in branches
                if branch.length >= 2
                    if bezier[]
                        DrawLineBezier(branch.start, branch.endpoint, thick[], RED)
                    else
                        DrawLineEx(branch.start, branch.endpoint, thick[], RED)
                    end
                end
            end

            # Draw UI panel
            DrawLine(580, 0, 580, GetScreenHeight(), Color(218, 218, 218, 255))
            DrawRectangle(580, 0, GetScreenWidth(), GetScreenHeight(), Color(232, 232, 232, 255))

            # Draw GUI controls
            #------------------------------------------------------------------------------
            do_slider_bar(Rectangle(640, 40, 120, 20), "Angle", @sprintf("%.0f", angle[]), angle, 0, 180)
            do_slider_bar(Rectangle(640, 70, 120, 20), "Length", @sprintf("%.0f", len[]), len, 12.0f0, 240.0f0)
            do_slider_bar(Rectangle(640, 100, 120, 20), "Decay", @sprintf("%.2f", branchDecay[]), branchDecay, 0.1f0, 0.78f0)
            do_slider_bar(Rectangle(640, 130, 120, 20), "Depth", @sprintf("%.0f", treeDepth[]), treeDepth, 1.0f0, 10.0f0)
            do_slider_bar(Rectangle(640, 160, 120, 20), "Thick", @sprintf("%.0f", thick[]), thick, 1, 8)
            do_check_box(Rectangle(640, 190, 20, 20), "Bezier", bezier)
            #------------------------------------------------------------------------------

            DrawFPS(10, 10)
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