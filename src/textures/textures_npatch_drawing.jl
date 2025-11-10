# include("../../src/RaylibWrapper.jl")
# using .RaylibWrapper

using RaylibWrapper

#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------

# Initialization
#--------------------------------------------------------------------------------------
const screenWidth = 800
const screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [textures] example - npatch drawing")

# NOTE: Textures MUST be loaded after Window initialization (OpenGL context is required)
# The resource file must be in a 'resources' folder next to the script.
#@show joinpath(@__MODULE__,"resources","ninepatch_button.png")
nPatchTexture = LoadTexture(joinpath(dirname(@__FILE__),"resources","ninepatch_button.png"))

mousePosition = Vector2(0, 0)
origin = Vector2(0.0f0, 0.0f0)

# Position and size of the n-patches
# In Julia, mutable structs are used, allowing fields to be modified directly.
dstRec1 = Rectangle(480.0f0, 160.0f0, 32.0f0, 32.0f0)
dstRec2 = Rectangle(160.0f0, 160.0f0, 32.0f0, 32.0f0)
dstRecH = Rectangle(160.0f0, 93.0f0, 32.0f0, 32.0f0)
dstRecV = Rectangle(92.0f0, 160.0f0, 32.0f0, 32.0f0)

# A 9-patch (NPATCH_NINE_PATCH) changes its sizes in both axes
# Julia's constructor syntax is used to initialize the NPatchInfo struct.
ninePatchInfo1 = NPatchInfo(Rectangle(0.0f0, 0.0f0, 64.0f0, 64.0f0), 12, 40, 12, 12, NPATCH_NINE_PATCH)
ninePatchInfo2 = NPatchInfo(Rectangle(0.0f0, 128.0f0, 64.0f0, 64.0f0), 16, 16, 16, 16, NPATCH_NINE_PATCH)

# A horizontal 3-patch (NPATCH_THREE_PATCH_HORIZONTAL) changes its sizes along the x axis only
h3PatchInfo = NPatchInfo(Rectangle(0.0f0, 64.0f0, 64.0f0, 64.0f0), 8, 8, 8, 8, NPATCH_THREE_PATCH_HORIZONTAL)

# A vertical 3-patch (NPATCH_THREE_PATCH_VERTICAL) changes its sizes along the y axis only
v3PatchInfo = NPatchInfo(Rectangle(0.0f0, 192.0f0, 64.0f0, 64.0f0), 6, 6, 6, 6, NPATCH_THREE_PATCH_VERTICAL)

SetTargetFPS(60)
#---------------------------------------------------------------------------------------

# Main game loop
while !WindowShouldClose()    # Detect window close button or ESC key
    # Update
    #----------------------------------------------------------------------------------
    global mousePosition = GetMousePosition()

    # Resize the n-patches based on mouse position
    dstRec1.width = mousePosition.x - dstRec1.x
    dstRec1.height = mousePosition.y - dstRec1.y
    dstRec2.width = mousePosition.x - dstRec2.x
    dstRec2.height = mousePosition.y - dstRec2.y
    dstRecH.width = mousePosition.x - dstRecH.x
    dstRecV.height = mousePosition.y - dstRecV.y

    # Set a minimum width and/or height
    if dstRec1.width < 1.0f0
        dstRec1.width = 1.0f0
    end
    if dstRec1.width > 300.0f0
        dstRec1.width = 300.0f0
    end
    if dstRec1.height < 1.0f0
        dstRec1.height = 1.0f0
    end
    if dstRec2.width < 1.0f0
        dstRec2.width = 1.0f0
    end
    if dstRec2.width > 300.0f0
        dstRec2.width = 300.0f0
    end
    if dstRec2.height < 1.0f0
        dstRec2.height = 1.0f0
    end
    if dstRecH.width < 1.0f0
        dstRecH.width = 1.0f0
    end
    if dstRecV.height < 1.0f0
        dstRecV.height = 1.0f0
    end
    #----------------------------------------------------------------------------------

    # Draw
    #----------------------------------------------------------------------------------
    BeginDrawing()

    ClearBackground(RAYWHITE)

    # Draw the n-patches
    DrawTextureNPatch(nPatchTexture, ninePatchInfo2, dstRec2, origin, 0.0f0, WHITE)
    DrawTextureNPatch(nPatchTexture, ninePatchInfo1, dstRec1, origin, 0.0f0, WHITE)
    DrawTextureNPatch(nPatchTexture, h3PatchInfo, dstRecH, origin, 0.0f0, WHITE)
    DrawTextureNPatch(nPatchTexture, v3PatchInfo, dstRecV, origin, 0.0f0, WHITE)

    # Draw the source texture for reference
    DrawRectangleLines(5, 88, 74, 266, BLUE)
    DrawTexture(nPatchTexture, 10, 93, WHITE)
    DrawText("TEXTURE", 15, 360, 10, DARKGRAY)

    DrawText("Move the mouse to stretch or shrink the n-patches", 10, 20, 20, DARKGRAY)

    EndDrawing()
    #----------------------------------------------------------------------------------
end

# De-Initialization
#--------------------------------------------------------------------------------------
UnloadTexture(nPatchTexture)      # Texture unloading

CloseWindow()               # Close window and OpenGL context
#--------------------------------------------------------------------------------------
