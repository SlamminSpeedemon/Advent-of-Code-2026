local file = fs.open('day3Input.txt', 'r')
--local file = fs.open('day3Test.txt', 'r')
local data = {}

while true do
    local line = file.readLine()
    if line == nil then
        break
    end

    data[#data+1] = line
    print(line)
end
file.close()

for i,v in ipairs(data) do
    local t={}
    v:gsub(".",function(c) table.insert(t,c) end)
    data[i] = t
end

--part 1
local sym = '#'

local function findSquares(array, xStart, yStart)
    --determines how many squares are present for a certain x,y location
    --note this will only iterate from top left to bottom right, to prevent double counting

    if xStart == #array or yStart == #array[1] then
        return 0
    end

    local squareCount = 0
    local maxIterations = 0

    if #array-xStart >= #array[1]-yStart then
        maxIterations = #array[1]-yStart+1
    elseif #array-xStart <= #array[1]-yStart then
        maxIterations = #array-xStart+1
    end

    
    --print('for start of '..xStart..' '..yStart..': '..maxIterations)
    for i = 1,maxIterations do
        --check if square
        local xCheck = xStart + i
        local yCheck = yStart + i
        --check if current is '#'
        --print(array[xCheck][yStart])

        if xCheck > #array then
            goto continue
        end

        if yCheck > #array[1] then
            goto continue
        end

        if array[xStart][yStart] == sym then
            if array[xCheck][yStart] == sym then
                if array[xStart][yCheck] == sym then
                    if array[xCheck][yCheck] == sym then
                        squareCount = squareCount + 1
                    end
                end
            end
        else
            --if current is not #, then just exit, save comp time
            return 0
        end

        ::continue::
    end

    -- --add a special check for the ends of the box
    -- if array[xStart][yStart] == sym and xStart ~= #array and yStart ~= #array[1] then
    --     if array[#array][yStart] == sym then
    --         if array[xStart][#array[1]] == sym then
    --             if array[#array][#array[1]] == sym then
    --                 squareCount = squareCount + 1
    --             end
    --         end
    --     end
    -- end

    return squareCount
end

-- iterate through data
local totalSquareCount = 0
for i,v in ipairs(data) do
    for j,v2 in ipairs(v) do
        --print('j is '..j)
        local squares = findSquares(data, i, j)
        --print('\ncurrent entry is '..tostring(v))
        --print('current char is '..v2)
        --print(tostring(i)..' '..tostring(j)..' has '..squares)
        totalSquareCount = totalSquareCount + squares
    end
end

print('unrotated pattern has '..totalSquareCount..' squares')

--part 2
local function findRotatedSquares(array, xStart, yStart)
    --determines how many squares by using vectors

    if xStart == #array or yStart == #array[1] or array[xStart][yStart] ~= sym then
        return 0
    end

    local squareCount = 0
    local maxX = #array-xStart
    local maxY = #array-yStart

    -- if maxX > maxY then
    --     maxX = maxY
    -- elseif maxY > maxX then
    --     maxY = maxX
    -- end
    --print('now starting with position '..xStart..','..yStart)

    for xDev = 0, maxX do
        for yDev = 0, maxY do
            if yDev == 0 then
                goto continue
            end

            local checkPositions = {
                {xStart+xDev, yStart+yDev}, --to the right and down
                {xStart+xDev+yDev, yStart+yDev-xDev}, --to the left and down
                {xStart+xDev+yDev-xDev, yStart+yDev-xDev-yDev}, --to the left and up
            }

            --print('check pos 1: '..checkPositions[1][1]..','..checkPositions[1][2])
            --local wait = read()

            
            
            local isValid = true
            for i, position in pairs(checkPositions) do
                if position[1] > #array or position[2] > #array[1] then
                    --exceeds array limits
                    --print('\t\t\texceeds array limits')
                    goto continue
                end

                
                if array[position[1]][position[2]] ~= sym then
                    isValid = false
                else
                   -- print('\t\t\thit '..i..' with '..position[1]..','..position[2])
                    --local wait = read()
                end
            end

            if isValid then 
                squareCount = squareCount + 1
                --print('added to counter: '..squareCount)
            end
            ::continue::
        end
    end
    return squareCount
end

local totalSquareCount = 0
--findRotatedSquares(data, 1, 5)
for i,v in ipairs(data) do
    for j,v2 in ipairs(v) do
        --print('j is '..j)
        local squares = findRotatedSquares(data, i, j)
        --print('current char is '..v2)
        --print(tostring(i)..' '..tostring(j)..' has '..squares)
        totalSquareCount = totalSquareCount + squares
    end
    print('finished running row '..i..' with count of '..totalSquareCount)
    sleep(0.01)
end
print('rotated pattern has '..totalSquareCount..' squares')