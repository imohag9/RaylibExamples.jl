module SnakeGame
using RaylibWrapper

# Some Defines
#----------------------------------------------------------------------------------
const SNAKE_LENGTH = 256
const SQUARE_SIZE = 31

#----------------------------------------------------------------------------------
# Types and Structures Definition
#----------------------------------------------------------------------------------
mutable struct Snake
    position::Vector2
    size::Vector2
    speed::Vector2
    color::Color
end

mutable struct Food
    position::Vector2
    size::Vector2
    active::Bool
    color::Color
end

#------------------------------------------------------------------------------------
# Global Variables Declaration
#------------------------------------------------------------------------------------
const screenWidth = 800
const screenHeight = 450

framesCounter = 0
gameOver = false
pause = false

fruit = Food(Vector2(0, 0), Vector2(0, 0), false, BLACK)
snake = Vector{Snake}(undef, SNAKE_LENGTH)
snakePosition = Vector{Vector2}(undef, SNAKE_LENGTH)
allowMove = false
offset = Vector2(0, 0)
counterTail = 0

#------------------------------------------------------------------------------------
# Module Functions Declaration
#------------------------------------------------------------------------------------
function InitGame()
    global framesCounter, gameOver, pause, counterTail, allowMove
    global offset, fruit, snake, snakePosition

    framesCounter = 0
    gameOver = false
    pause = false

    counterTail = 1
    allowMove = false

    offset.x = screenWidth % SQUARE_SIZE
    offset.y = screenHeight % SQUARE_SIZE

    for i in 1:SNAKE_LENGTH
        snake[i] = Snake(
            Vector2(offset.x / 2, offset.y / 2),
            Vector2(SQUARE_SIZE, SQUARE_SIZE),
            Vector2(SQUARE_SIZE, 0),
            i == 1 ? DARKBLUE : BLUE
        )
        snakePosition[i] = Vector2(0.0, 0.0)
    end

    fruit.size = Vector2(SQUARE_SIZE, SQUARE_SIZE)
    fruit.color = SKYBLUE
    fruit.active = false
end

function UpdateGame()
    global gameOver, pause, framesCounter, allowMove, counterTail, fruit

    if !gameOver
        if IsKeyPressed(KEY_P)
            pause = !pause
        end

        if !pause
            # Player control
            if IsKeyPressed(KEY_RIGHT) && snake[1].speed.x == 0 && allowMove
                snake[1].speed = Vector2(SQUARE_SIZE, 0)
                allowMove = false
            end
            if IsKeyPressed(KEY_LEFT) && snake[1].speed.x == 0 && allowMove
                snake[1].speed = Vector2(-SQUARE_SIZE, 0)
                allowMove = false
            end
            if IsKeyPressed(KEY_UP) && snake[1].speed.y == 0 && allowMove
                snake[1].speed = Vector2(0, -SQUARE_SIZE)
                allowMove = false
            end
            if IsKeyPressed(KEY_DOWN) && snake[1].speed.y == 0 && allowMove
                snake[1].speed = Vector2(0, SQUARE_SIZE)
                allowMove = false
            end

            # Snake movement
            for i in 1:counterTail
                snakePosition[i] = snake[i].position
            end

            if framesCounter % 5 == 0
                for i in 1:counterTail
                    if i == 1
                        snake[1].position.x += snake[1].speed.x
                        snake[1].position.y += snake[1].speed.y
                        allowMove = true
                    else
                        snake[i].position = snakePosition[i-1]
                    end
                end
            end

            # Wall behaviour
            if (snake[1].position.x >= (screenWidth - offset.x)) ||
               (snake[1].position.y >= (screenHeight - offset.y)) ||
               (snake[1].position.x < offset.x / 2) || (snake[1].position.y < offset.y / 2)
                gameOver = true
            end

            # Collision with yourself
            for i in 2:counterTail
                if snake[1].position.x == snake[i].position.x && snake[1].position.y == snake[i].position.y
                    gameOver = true
                end
            end

            # Fruit position calculation
            if !fruit.active
                fruit.active = true
                
                while true
                    collides = false
                    fruit.position = Vector2(
                        GetRandomValue(0, (screenWidth ÷ SQUARE_SIZE) - 1) * SQUARE_SIZE + offset.x / 2,
                        GetRandomValue(0, (screenHeight ÷ SQUARE_SIZE) - 1) * SQUARE_SIZE + offset.y / 2
                    )

                    for i in 1:counterTail
                        if fruit.position.x == snake[i].position.x && fruit.position.y == snake[i].position.y
                            collides = true
                            break
                        end
                    end

                    if !collides
                        break
                    end
                end
            end

            # Collision with fruit
            if CheckCollisionRecs(
                Rectangle(snake[1].position.x, snake[1].position.y, snake[1].size.x, snake[1].size.y),
                Rectangle(fruit.position.x, fruit.position.y, fruit.size.x, fruit.size.y)
            )
                snake[counterTail + 1].position = snakePosition[counterTail]
                counterTail += 1
                fruit.active = false
            end

            framesCounter += 1
        end
    else
        if IsKeyPressed(KEY_ENTER)
            InitGame()
            gameOver = false
        end
    end
end

function DrawGame()
    BeginDrawing()
    ClearBackground(RAYWHITE)

    if !gameOver
        # --- ADDED: Define and draw the red border ---
        borderRect = Rectangle(
            offset.x / 2,
            offset.y / 2,
            screenWidth - offset.x,
            screenHeight - offset.y
        )
        DrawRectangleLinesEx(borderRect, 4, RED)
        # --- END OF ADDED CODE ---

        # Draw grid lines
        for i in 0:(screenWidth ÷ SQUARE_SIZE)
            DrawLineV(
                Vector2(SQUARE_SIZE * i + offset.x / 2, offset.y / 2),
                Vector2(SQUARE_SIZE * i + offset.x / 2, screenHeight - offset.y / 2),
                LIGHTGRAY
            )
        end

        for i in 0:(screenHeight ÷ SQUARE_SIZE)
            DrawLineV(
                Vector2(offset.x / 2, SQUARE_SIZE * i + offset.y / 2),
                Vector2(screenWidth - offset.x / 2, SQUARE_SIZE * i + offset.y / 2),
                LIGHTGRAY
            )
        end

        # Draw snake
        for i in 1:counterTail
            DrawRectangleV(snake[i].position, snake[i].size, snake[i].color)
        end

        # Draw fruit
        DrawRectangleV(fruit.position, fruit.size, fruit.color)

        if pause
            DrawText("GAME PAUSED", screenWidth ÷ 2 - MeasureText("GAME PAUSED", 40) ÷ 2, screenHeight ÷ 2 - 40, 40, GRAY)
        end
    else
        DrawText(
            "PRESS [ENTER] TO PLAY AGAIN",
            GetScreenWidth() ÷ 2 - MeasureText("PRESS [ENTER] TO PLAY AGAIN", 20) ÷ 2,
            GetScreenHeight() ÷ 2 - 50,
            20,
            GRAY
        )
    end

    EndDrawing()
end

function UnloadGame()
    # Nothing to do
end

function UpdateDrawFrame()
    UpdateGame()
    DrawGame()
end

#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    InitWindow(screenWidth, screenHeight, "classic game: snake")
    InitGame()
    SetTargetFPS(60)

    while !WindowShouldClose()
        UpdateDrawFrame()
    end

    UnloadGame()
    CloseWindow()
end

# Run the game
main()

end