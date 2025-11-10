module Tetris
using RaylibWrapper
using Printf
using CEnum
#TODO
#----------------------------------------------------------------------------------
# Some Defines
#----------------------------------------------------------------------------------
const SQUARE_SIZE = 20
const GRID_HORIZONTAL_SIZE = 12
const GRID_VERTICAL_SIZE = 20
const LATERAL_SPEED = 10
const TURNING_SPEED = 12
const FAST_FALL_AWAIT_COUNTER = 30
const FADING_TIME = 33

#----------------------------------------------------------------------------------
# Types and Structures Definition
#----------------------------------------------------------------------------------
@cenum GridSquare::UInt32 begin
    EMPTY = 0
    MOVING = 1
    FULL = 2
    BLOCK = 3
    FADING = 4
end

#------------------------------------------------------------------------------------
# Global Variables Declaration
#------------------------------------------------------------------------------------
const screenWidth = 800
const screenHeight = 450

gameOver = false
pause = false

# Matrices
grid = Base.Matrix{GridSquare}(undef, GRID_HORIZONTAL_SIZE, GRID_VERTICAL_SIZE)
piece = Base.Matrix{GridSquare}(undef, 4, 4)
incomingPiece = Base.Matrix{GridSquare}(undef, 4, 4)

# Active piece position
piecePositionX = 0
piecePositionY = 0

# Game parameters
fadingColor = GRAY
beginPlay = true
pieceActive = false
detection = false
lineToDelete = false

# Statistics
level = 1
lines = 0

# Counters
gravityMovementCounter = 0
lateralMovementCounter = 0
turnMovementCounter = 0
fastFallMovementCounter = 0
fadeLineCounter = 0

# Based on level
gravitySpeed = 30

#------------------------------------------------------------------------------------
# Module Functions Declaration
#------------------------------------------------------------------------------------

# Forward declarations for clarity
function InitGame() end
function UpdateGame() end
function DrawGame() end
function UnloadGame() end
function UpdateDrawFrame() end
function CreatePiece() end
function GetRandomPiece() end
function ResolveFallingMovement() end
function ResolveLateralMovement() end
function ResolveTurnMovement() end
function CheckDetection() end
function CheckCompletion() end
function DeleteCompleteLines() end


# Initialize game variables
function InitGame()
    global level, lines, fadingColor, piecePositionX, piecePositionY, pause
    global beginPlay, pieceActive, detection, lineToDelete
    global gravityMovementCounter, lateralMovementCounter, turnMovementCounter
    global fastFallMovementCounter, fadeLineCounter, gravitySpeed, grid

    level = 1
    lines = 0
    fadingColor = GRAY
    piecePositionX = 0
    piecePositionY = 0
    pause = false
    beginPlay = true
    pieceActive = false
    detection = false
    lineToDelete = false

    gravityMovementCounter = 0
    lateralMovementCounter = 0
    turnMovementCounter = 0
    fastFallMovementCounter = 0
    fadeLineCounter = 0
    gravitySpeed = 30

    # Initialize grid
    for i in 1:GRID_HORIZONTAL_SIZE, j in 1:GRID_VERTICAL_SIZE
        if (j == GRID_VERTICAL_SIZE) || (i == 1) || (i == GRID_HORIZONTAL_SIZE)
            grid[i, j] = BLOCK
        else
            grid[i, j] = EMPTY
        end
    end

    # Initialize incoming piece matrix
    for i in 1:4, j in 1:4
        incomingPiece[i, j] = EMPTY
    end
end

function GetRandomPiece()
    global incomingPiece
    
    random = rand(0:6)
    
    # Clear the incoming piece
    for i in 1:4, j in 1:4
        incomingPiece[i, j] = EMPTY
    end

    if random == 0      # Cube
        incomingPiece[2, 2] = MOVING; incomingPiece[3, 2] = MOVING
        incomingPiece[2, 3] = MOVING; incomingPiece[3, 3] = MOVING
    elseif random == 1  # L
        incomingPiece[2, 1] = MOVING; incomingPiece[2, 2] = MOVING
        incomingPiece[2, 3] = MOVING; incomingPiece[3, 3] = MOVING
    elseif random == 2  # L inverse
        incomingPiece[2, 3] = MOVING; incomingPiece[3, 1] = MOVING
        incomingPiece[3, 2] = MOVING; incomingPiece[3, 3] = MOVING
    elseif random == 3  # Straight
        incomingPiece[1, 2] = MOVING; incomingPiece[2, 2] = MOVING
        incomingPiece[3, 2] = MOVING; incomingPiece[4, 2] = MOVING
    elseif random == 4  # T
        incomingPiece[2, 1] = MOVING; incomingPiece[2, 2] = MOVING
        incomingPiece[2, 3] = MOVING; incomingPiece[3, 2] = MOVING
    elseif random == 5  # S
        incomingPiece[2, 2] = MOVING; incomingPiece[3, 2] = MOVING
        incomingPiece[3, 3] = MOVING; incomingPiece[4, 3] = MOVING
    elseif random == 6  # S inverse
        incomingPiece[2, 3] = MOVING; incomingPiece[3, 3] = MOVING
        incomingPiece[3, 2] = MOVING; incomingPiece[4, 2] = MOVING
    end
end

function CreatePiece()
    global piecePositionX, piecePositionY, beginPlay, piece, incomingPiece, grid

    piecePositionX = (GRID_HORIZONTAL_SIZE - 4) ÷ 2
    piecePositionY = 0

    if beginPlay
        GetRandomPiece()
        beginPlay = false
    end

    # Assign incoming piece to the actual piece
    piece .= incomingPiece

    # Get a new random incoming piece
    GetRandomPiece()

    # Assign the piece to the grid
    for i in (piecePositionX + 1):(piecePositionX + 4)
        for j in 1:4
            if piece[i - piecePositionX, j] == MOVING
                grid[i, j] = MOVING
            end
        end
    end

    return true
end

function CheckDetection()
    global detection, grid
    
    for j in (GRID_VERTICAL_SIZE - 1):-1:1
        for i in 2:(GRID_HORIZONTAL_SIZE - 1)
            if grid[i, j] == MOVING && (grid[i, j + 1] == FULL || grid[i, j + 1] == BLOCK)
                detection = true
            end
        end
    end
end

function ResolveFallingMovement()
    global detection, pieceActive, grid, piecePositionY

    if detection
        for j in (GRID_VERTICAL_SIZE - 1):-1:1
            for i in 2:(GRID_HORIZONTAL_SIZE - 1)
                if grid[i, j] == MOVING
                    grid[i, j] = FULL
                    detection = false
                    pieceActive = false
                end
            end
        end
    else
        for j in (GRID_VERTICAL_SIZE - 1):-1:1
            for i in 2:(GRID_HORIZONTAL_SIZE - 1)
                if grid[i, j] == MOVING
                    grid[i, j + 1] = MOVING
                    grid[i, j] = EMPTY
                end
            end
        end
        piecePositionY += 1
    end
end

function CheckCompletion()
    global lineToDelete, grid

    for j in (GRID_VERTICAL_SIZE - 1):-1:1
        calculator = 0
        for i in 2:(GRID_HORIZONTAL_SIZE - 1)
            if grid[i, j] == FULL
                calculator += 1
            end

            if calculator == GRID_HORIZONTAL_SIZE - 2
                lineToDelete = true
                for z in 2:(GRID_HORIZONTAL_SIZE - 1)
                    grid[z, j] = FADING
                end
            end
        end
    end
end

function ResolveLateralMovement()
    collision = false

    if IsKeyDown(KEY_LEFT)
        # Check for collision on the left
        for j in (GRID_VERTICAL_SIZE - 1):-1:1
            for i in 2:(GRID_HORIZONTAL_SIZE - 1)
                if grid[i, j] == MOVING
                    if (i - 1 == 1) || (grid[i - 1, j] == FULL)
                        collision = true
                    end
                end
            end
        end

        if !collision
            for j in (GRID_VERTICAL_SIZE - 1):-1:1
                for i in 2:(GRID_HORIZONTAL_SIZE - 1)
                    if grid[i, j] == MOVING
                        grid[i - 1, j] = MOVING
                        grid[i, j] = EMPTY
                    end
                end
            end
            global piecePositionX -= 0.01
        end

    elseif IsKeyDown(KEY_RIGHT)
        # Check for collision on the right
        for j in (GRID_VERTICAL_SIZE - 1):-1:1
            for i in 2:(GRID_HORIZONTAL_SIZE - 1)
                if grid[i, j] == MOVING
                    if (i + 1 == GRID_HORIZONTAL_SIZE) || (grid[i + 1, j] == FULL)
                        collision = true
                    end
                end
            end
        end

        if !collision
            for j in (GRID_VERTICAL_SIZE - 1):-1:1
                for i in (GRID_HORIZONTAL_SIZE - 1):-1:2
                    if grid[i, j] == MOVING
                        grid[i + 1, j] = MOVING
                        grid[i, j] = EMPTY
                    end
                end
            end
            global piecePositionX += 1
        end
    end
    
    return collision
end

function ResolveTurnMovement()
    global piece, grid

    if IsKeyDown(KEY_UP)
        # Rudimentary collision check for rotation - a full check is very verbose
        # This simple check prevents rotation into a FULL or BLOCK square
        checker = false
        tempPiece = rotr90(piece) # Rotate a temporary copy

        for j in 1:4, i in 1:4
            if tempPiece[i,j] == MOVING
                # Check if the new position is outside the bounds or hits a solid block
                newGridX = piecePositionX + i
                newGridY = piecePositionY + j
                if newGridX < 2 || newGridX > GRID_HORIZONTAL_SIZE - 1 || newGridY > GRID_VERTICAL_SIZE - 1 || grid[newGridX, newGridY] == FULL || grid[newGridX, newGridY] == BLOCK
                    checker = true
                    break
                end
            end
        end
        if checker
            return false # Rotation failed
        end

        # If no collision, apply the rotation
        piece .= tempPiece

        # Clear old moving blocks
        for j in (GRID_VERTICAL_SIZE-1):-1:1
            for i in 2:(GRID_HORIZONTAL_SIZE-1)
                if grid[i,j] == MOVING
                    grid[i,j] = EMPTY
                end
            end
        end

        # Add new rotated moving blocks
        for j in 1:4
            for i in 1:4
                if piece[i,j] == MOVING
                    grid[piecePositionX + i, piecePositionY + j] = MOVING
                end
            end
        end

        return true
    end

    return false
end

function DeleteCompleteLines()
    global lines, grid
    deletedLines = 0

    for j in (GRID_VERTICAL_SIZE - 1):-1:1
        while grid[2, j] == FADING
            for i in 2:(GRID_HORIZONTAL_SIZE - 1)
                grid[i, j] = EMPTY
            end

            # Move all rows above down
            for j2 in (j-1):-1:1
                for i2 in 2:(GRID_HORIZONTAL_SIZE - 1)
                    if grid[i2, j2] == FULL || grid[i2, j2] == FADING
                        grid[i2, j2 + 1] = grid[i2, j2]
                        grid[i2, j2] = EMPTY
                    end
                end
            end
            deletedLines += 1
        end
    end
    lines += deletedLines
end

# Update game (one frame)
function UpdateGame()
    global gameOver, pause, lineToDelete, pieceActive, fastFallMovementCounter
    global gravityMovementCounter, lateralMovementCounter, turnMovementCounter
    global fadeLineCounter, fadingColor, gravitySpeed

    if !gameOver
        if IsKeyPressed(KEY_P)
            pause = !pause
        end

        if !pause
            if !lineToDelete
                if !pieceActive
                    pieceActive = CreatePiece()
                    fastFallMovementCounter = 0
                else
                    fastFallMovementCounter += 1
                    gravityMovementCounter += 1
                    lateralMovementCounter += 1
                    turnMovementCounter += 1

                    if IsKeyPressed(KEY_LEFT) || IsKeyPressed(KEY_RIGHT)
                        lateralMovementCounter = LATERAL_SPEED
                    end
                    if IsKeyPressed(KEY_UP)
                        turnMovementCounter = TURNING_SPEED
                    end
                    if IsKeyDown(KEY_DOWN) && fastFallMovementCounter >= FAST_FALL_AWAIT_COUNTER
                        gravityMovementCounter += gravitySpeed
                    end

                    if gravityMovementCounter >= gravitySpeed
                        CheckDetection()
                        ResolveFallingMovement()
                        CheckCompletion()
                        gravityMovementCounter = 0
                    end

                    if lateralMovementCounter >= LATERAL_SPEED
                        if ResolveLateralMovement()
                            lateralMovementCounter = 0
                        end
                    end
                    
                    if turnMovementCounter >= TURNING_SPEED
                        if ResolveTurnMovement()
                            turnMovementCounter = 0
                        end
                    end
                end

                # Game over logic
                for j in 1:2
                    for i in 2:(GRID_HORIZONTAL_SIZE - 1)
                        if grid[i, j] == FULL
                            gameOver = true
                        end
                    end
                end
            else
                fadeLineCounter += 1
                fadingColor = (fadeLineCounter ÷ 8) % 2 == 0 ? MAROON : GRAY

                if fadeLineCounter >= FADING_TIME
                    DeleteCompleteLines()
                    fadeLineCounter = 0
                    lineToDelete = false
                end
            end
        end
    else
        if IsKeyPressed(KEY_ENTER)
            InitGame()
            gameOver = false
        end
    end
end

# Draw game (one frame)
function DrawGame()
    BeginDrawing()
    ClearBackground(RAYWHITE)

    if !gameOver
        # Draw gameplay area
        offset = Vector2(
            screenWidth / 2 - (GRID_HORIZONTAL_SIZE * SQUARE_SIZE / 2) - 50,
            screenHeight / 2 - ((GRID_VERTICAL_SIZE - 1) * SQUARE_SIZE / 2) + SQUARE_SIZE * 2 - 50
        )
        
        start_x = offset.x

        for j in 1:GRID_VERTICAL_SIZE
            for i in 1:GRID_HORIZONTAL_SIZE
                pos_x = offset.x + (i - 1) * SQUARE_SIZE
                pos_y = offset.y + (j - 1) * SQUARE_SIZE

                if grid[i, j] == EMPTY
                    DrawRectangleLines(pos_x, pos_y, SQUARE_SIZE, SQUARE_SIZE, LIGHTGRAY)
                elseif grid[i, j] == FULL
                    DrawRectangle(pos_x, pos_y, SQUARE_SIZE, SQUARE_SIZE, GRAY)
                elseif grid[i, j] == MOVING
                    DrawRectangle(pos_x, pos_y, SQUARE_SIZE, SQUARE_SIZE, DARKGRAY)
                elseif grid[i, j] == BLOCK
                    DrawRectangle(pos_x, pos_y, SQUARE_SIZE, SQUARE_SIZE, LIGHTGRAY)
                elseif grid[i, j] == FADING
                    DrawRectangle(pos_x, pos_y, SQUARE_SIZE, SQUARE_SIZE, fadingColor)
                end
            end
        end

        # Draw incoming piece
        offset.x = 500
        offset.y = 45
        
        for j in 1:4
            for i in 1:4
                pos_x = offset.x + (i - 1) * SQUARE_SIZE
                pos_y = offset.y + (j - 1) * SQUARE_SIZE
                if incomingPiece[i, j] == EMPTY
                    DrawRectangleLines(pos_x, pos_y, SQUARE_SIZE, SQUARE_SIZE, LIGHTGRAY)
                elseif incomingPiece[i, j] == MOVING
                    DrawRectangle(pos_x, pos_y, SQUARE_SIZE, SQUARE_SIZE, GRAY)
                end
            end
        end

        DrawText("INCOMING:", offset.x, offset.y - 20, 10, GRAY)
        DrawText(@sprintf("LINES: %04i", lines), offset.x, offset.y + SQUARE_SIZE * 4 + 20, 10, GRAY)

        if pause
            DrawText("GAME PAUSED", screenWidth ÷ 2 - MeasureText("GAME PAUSED", 40) ÷ 2, screenHeight ÷ 2 - 40, 40, GRAY)
        end
    else
        DrawText("PRESS [ENTER] TO PLAY AGAIN", GetScreenWidth() ÷ 2 - MeasureText("PRESS [ENTER] TO PLAY AGAIN", 20) ÷ 2, GetScreenHeight() ÷ 2 - 50, 20, GRAY)
    end

    EndDrawing()
end

# Unload game variables
function UnloadGame()
    # Not used in this example
end

# Update and Draw (one frame)
function UpdateDrawFrame()
    UpdateGame()
    DrawGame()
end

#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    InitWindow(screenWidth, screenHeight, "classic game: tetris")
    InitGame()
    SetTargetFPS(60)

    # Main game loop
    while !WindowShouldClose()
        UpdateDrawFrame()
    end

    UnloadGame()
    CloseWindow()
end

# Run the game
main()

end