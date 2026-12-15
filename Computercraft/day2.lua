local file = fs.open('day2Input.txt', 'r')
local data = {}


while true do
    local char = file.read(1)
    if char == nil then
        break
    end

    data[#data+1] = char
    --print(char)
end

file.close()

local series = 'roygbvroygbv'

--solve part 1
print('solving part 1, with data length', #data)
local totalMoved = 0
local currentPos = 'r'

for i,v in ipairs(data) do
    local currentIndex = string.find(series, currentPos)
    --print('current index', currentIndex)
    local nextIndex = string.find(series, v, currentIndex+1)
    --print('next index', nextIndex)

    local move = nextIndex-currentIndex
    --print('moved ', totalMoved)
    totalMoved = totalMoved + move

    currentPos = v
end

print('part1 total movement is '..totalMoved)

--solve part 2
local counts = {
    ['r'] = 0,
    ['o'] = 0,
    ['y'] = 0,
    ['g'] = 0,
    ['b'] = 0,
    ['v'] = 0
}

for i,v in ipairs(data) do
    counts[v] = counts[v] + 1
end


local maxMove = counts['r']*6

for key,value in pairs(counts) do
    print(key..' '..tostring(value))

    if value > 0 and key ~= 'r' then 
        maxMove = maxMove + (value-1)*6+5 
    elseif value == 0 and key ~= 'r' then
        maxMove = maxMove - 1
    end
end

print('max move is '..maxMove)