local file = fs.open('day1Input.txt', 'r')
local data = {}

while true do
    local line = file.readLine()
    if line == nil then
        break
    end

    data[#data+1] = tonumber(line)
end

file.close()

local mostCommons = {} --table with {number, occurence}

for i, v in pairs(data) do
    for j, v2 in pairs(mostCommons) do
        if v == v2[1] then
            --occurence already in table, increment occurence
            mostCommons[j][2] = mostCommons[j][2] + 1
            goto continue
        end
    end

    --occurence not in table, add it
    mostCommons[#mostCommons+1] = {v, 1}

    ::continue::
end

--print('occurences of numbers:', mostCommons)

--find most common 3
local maxes = {{0, 0}, {0, 0}, {0, 0}} --{number, occurence}

for i,v in pairs(mostCommons) do
    if v[2] > maxes[1][2] then
        maxes[3] = maxes[2]
        maxes[2] = maxes[1]
        maxes[1] = v
    elseif v[2] > maxes[2][2] then
        maxes[3] = maxes[2]
        maxes[2] = v
    elseif v[2] > maxes[3][2] then
        maxes[3] = v
    end
end

print('most common 3 numbers:')
for i,v in pairs(maxes) do
    print(v[1], 'occurred', v[2], 'times')
end

print('part 1: final answer:', maxes[1][1]*maxes[2][1]*maxes[3][1])

--find least common 3
local mins = {{0, 999}, {0, 999}, {0, 999}} --{number, occurence}

for i,v in pairs(mostCommons) do
    if v[2] < mins[1][2] then
        mins[3] = mins[2]
        mins[2] = mins[1]
        mins[1] = v
    elseif v[2] < mins[2][2] then
        mins[3] = mins[2]
        mins[2] = v
    elseif v[2] < mins[3][2] then
        mins[3] = v
    end
end

print('least common 3 numbers:')
for i,v in pairs(mins) do
    print(v[1], 'occurred', v[2], 'times')
end
print('part 2: final answer:', mins[1][1]*mins[2][1]*mins[3][1])