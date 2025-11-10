mutable struct Snake <: AbstractEnemy
    rect::Rectangle
    active::Bool
    is_hit::Bool
    velocity::Float32
end

mutable struct Dingo <: AbstractEnemy
    rect::Rectangle
    active::Bool
    is_hit::Bool
    velocity::Float32
end

mutable struct Owl <: AbstractEnemy
    rect::Rectangle
    branch_pos::Vector2
    active::Bool
    is_hit::Bool
    velocity::Float32
end

const SNAKESPAWNCHANCE = 30
const DINGOSPAWNCHANCE = 30
const OWLSPAWNCHANCE = 30

function spawn_snake!(game::Game, tree_x::Float32, occupied_slots::Vector{Int})
    # <-- MODIFIED: Corrected field name
    if rand(1:100) > SNAKESPAWNCHANCE + game.progressionSpawnChance || game.seasonState == WINTER return end
    
    for snake in game.snakes
        if !snake.active
            slot = rand(0:4)
            while slot in occupied_slots; slot = rand(0:4); end
            push!(occupied_slots, slot)

            snake.rect.x = tree_x - 15
            snake.rect.y = 25 + (game.screenHeight/5) * slot
            snake.active = true
            snake.is_hit = false
            snake.velocity = 0.0
            return
        end
    end
end

function spawn_dingo!(game::Game, tree_x::Float32, occupied_slots::Vector{Int})
    # <-- MODIFIED: Corrected field name
    if rand(1:100) > DINGOSPAWNCHANCE + game.progressionSpawnChance || game.seasonState != SPRING return end
    
    for dingo in game.dingos
        if !dingo.active
            slot = rand(1:3)
            while slot in occupied_slots; slot = rand(1:3); end
            push!(occupied_slots, slot)

            dingo.rect.x = tree_x - 15
            dingo.rect.y = 25 + (game.screenHeight/5) * slot
            dingo.active = true
            dingo.is_hit = false
            dingo.velocity = 0.0
            return
        end
    end
end

function spawn_owl!(game::Game, tree_x::Float32, occupied_slots::Vector{Int})
    # <-- MODIFIED: Corrected field name
    if rand(1:100) > OWLSPAWNCHANCE + game.progressionSpawnChance || game.seasonState != WINTER return end

    for owl in game.owls
        if !owl.active
            slot = rand(1:3)
            while slot in occupied_slots; slot = rand(1:3); end
            push!(occupied_slots, slot)

            owl.rect.x = tree_x - 15
            owl.rect.y = 25 + (game.screenHeight/5) * slot
            owl.branch_pos = Vector2(owl.rect.x, owl.rect.y + 64)
            owl.active = true
            owl.is_hit = false
            owl.velocity = 0.0
            return
        end
    end
end

"""
Updates all active enemies, handling their movement and collisions with the player.
"""
function update_enemies!(game::Game)
    speed = SPEED * game.speedMod

    # --- Update Snakes ---
    for snake in game.snakes
        if snake.active
            if !snake.is_hit
                # Scroll with the screen
                snake.rect.x -= speed

                # Check for collision with the player
                if CheckCollisionRecs(game.playerBounds, snake.rect)
                    if game.koalaState == KICK
                        snake.is_hit = true
                        game.score += SNAKESCORE
                        game.killCounter = min(game.killCounter + 1, 128)
                        game.killHistory[game.killCounter] = 1 # 1 for snake
                        PlaySound(game.fxDieSnake)
                    else
                        game.finishScreen = 1
                        game.killer = 1 # Digested by a snake
                        PlaySound(game.fxDieSnake)
                    end
                end
            else
                # If hit, the snake falls off the screen
                snake.rect.x -= speed * 1.5
                snake.rect.y += snake.velocity
                snake.velocity += GRAVITY / 2.0
            end

            # Deactivate if it moves off-screen
            if snake.rect.x < -snake.rect.width
                snake.active = false
            end
        end
    end

    # --- Update Dingos ---
    for dingo in game.dingos
        if dingo.active
            if !dingo.is_hit
                dingo.rect.x -= speed
                if CheckCollisionRecs(game.playerBounds, dingo.rect)
                    if game.koalaState == KICK
                        dingo.is_hit = true
                        game.score += DINGOSCORE
                        game.killCounter = min(game.killCounter + 1, 128)
                        game.killHistory[game.killCounter] = 2 # 2 for dingo
                        PlaySound(game.fxDieDingo)
                    else
                        game.finishScreen = 1
                        game.killer = 2 # A dingo took your life
                        PlaySound(game.fxDieDingo)
                    end
                end
            else
                dingo.rect.x -= speed * 1.5
                dingo.rect.y += dingo.velocity
                dingo.velocity += GRAVITY / 2.0
            end

            if dingo.rect.x < -dingo.rect.width
                dingo.active = false
            end
        end
    end
    
    # --- Update Owls ---
    for owl in game.owls
        if owl.active
            if !owl.is_hit
                owl.rect.x -= speed
                owl.branch_pos.x -= speed # The branch scrolls as well
                if CheckCollisionRecs(game.playerBounds, owl.rect)
                    if game.koalaState == KICK
                        owl.is_hit = true
                        game.score += OWLSCORE
                        game.killCounter = min(game.killCounter + 1, 128)
                        game.killHistory[game.killCounter] = 3 # 3 for owl
                        PlaySound(game.fxDieOwl)
                    else
                        game.finishScreen = 1
                        game.killer = 3 # Turned into an owl pellet
                        PlaySound(game.fxDieOwl)
                    end
                end
            else
                owl.rect.x -= speed * 1.5
                owl.rect.y += owl.velocity
                owl.velocity += GRAVITY / 2.0
            end

            if owl.rect.x < -owl.rect.width
                owl.active = false
            end
        end
    end

    # Update the global enemy animation counter
    game.enemyAnimCounter += 1
end

function draw_enemies(game::Game)
    # --- Draw Snakes ---
    for snake in game.snakes
        if snake.active
            # Determine which frame of the animation to draw
            frame_width = gameplay_enemy_snake.width / 3
            anim_frame = floor(Int, game.enemyAnimCounter / 8) % 3
            snake_sprite = Rectangle(
                gameplay_enemy_snake.x + anim_frame * frame_width,
                gameplay_enemy_snake.y,
                frame_width,
                gameplay_enemy_snake.height
            )
            
            # Adjust drawing position to align sprite with collision box
            draw_pos = Vector2(snake.rect.x - 15, snake.rect.y - 30)
            DrawTextureRec(game.atlas01, snake_sprite, draw_pos, WHITE)
        end
    end

    # --- Draw Dingos ---
    for dingo in game.dingos
        if dingo.active
            frame_width = gameplay_enemy_dingo.width / 3
            anim_frame = floor(Int, game.enemyAnimCounter / 8) % 3
            dingo_sprite = Rectangle(
                gameplay_enemy_dingo.x + anim_frame * frame_width,
                gameplay_enemy_dingo.y,
                frame_width,
                gameplay_enemy_dingo.height
            )
            
            draw_pos = Vector2(dingo.rect.x - 15, dingo.rect.y - 30)
            DrawTextureRec(game.atlas01, dingo_sprite, draw_pos, WHITE)
        end
    end

    # --- Draw Owls ---
    for owl in game.owls
        if owl.active
            # An owl sits on a branch, so we draw the branch first
            DrawTextureRec(game.atlas02, gameplay_props_owl_branch, owl.branch_pos, WHITE)

            frame_width = gameplay_enemy_owl.width / 3
            anim_frame = floor(Int, game.enemyAnimCounter / 8) % 3
            owl_sprite = Rectangle(
                gameplay_enemy_owl.x + anim_frame * frame_width,
                gameplay_enemy_owl.y,
                frame_width,
                gameplay_enemy_owl.height
            )

            draw_pos = Vector2(owl.rect.x - 15, owl.rect.y - 30)
            DrawTextureRec(game.atlas01, owl_sprite, draw_pos, WHITE)
        end
    end
end