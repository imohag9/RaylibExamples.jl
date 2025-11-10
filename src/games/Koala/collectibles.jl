@enum LeafType LIL_A LIL_B MID BIG

mutable struct Leaf <: AbstractCollectible
    rect::Rectangle
    active::Bool
    type::LeafType
    on_right_side::Bool
end

const LEAVESTOTRANSFORM = 100

function spawn_leaf!(game::Game, tree_x::Float32, enemy_slots::Vector{Int})
    num_to_spawn = rand(1:3)
    
    spawned_slots = Int[]

    for _ in 1:num_to_spawn
        for leaf in game.leaves
            if !leaf.active
                # Find a random vertical slot that is NOT occupied by an enemy or another leaf
                slot = rand(0:4)
                while slot in enemy_slots || slot in spawned_slots
                    slot = rand(0:4)
                end
                push!(spawned_slots, slot)
                
                leaf.active = true
                leaf.on_right_side = rand(Bool)
                leaf.rect.width = 30
                leaf.rect.height = 30
                leaf.rect.y = 30 + (game.screenHeight / 5) * slot
                leaf.rect.x = tree_x + (leaf.on_right_side ? 18 : -25)
                
                # Determine leaf type (worth more points/leaves)
                rand_val = rand(1:100)
                if rand_val <= 24; leaf.type = LIL_A;
                elseif rand_val <= 50; leaf.type = LIL_B;
                elseif rand_val <= 75; leaf.type = MID;
                else leaf.type = BIG;
                end
                
                break # Move to the next leaf to spawn
            end
        end
    end
end