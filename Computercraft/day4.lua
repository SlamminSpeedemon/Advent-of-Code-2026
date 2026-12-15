local file = fs.open('day4Input.txt', 'r')
--local file = fs.open('day4Test.txt', 'r')
local rawData = {}

while true do
    local line = file.readLine()
    if line == nil then
        break
    end

    rawData[#rawData+1] = line
    --print(line)
end
file.close()

--convert to table of table with chars
local data = {}
for i,v in ipairs(rawData) do
    local t={}
    v:gsub(".",function(c) table.insert(t,c) end)
    data[i] = t
end

--solve part 1
local wildCard = '?'

local function comparePhrases(splitPhrases)
    --compares phrase to each other
    --returns true if all are same
    --wildcard always matches

    for i, phrase in ipairs(splitPhrases) do
        local origPhrase = {}
        phrase:gsub(".",function(c) table.insert(origPhrase,c) end)
        for j = i+1, #splitPhrases do
            local comparePhrase = {}
            splitPhrases[j]:gsub(".",function(c) table.insert(comparePhrase,c) end)
            --print('\t\tcomparing: '..phrase..' and '..splitPhrases[j])
            for k = 1, #origPhrase do
                if origPhrase[k] ~= comparePhrase[k] then
                    --check if wildcard
                    if origPhrase[k] ~= wildCard and comparePhrase[k] ~= wildCard then
                        --neither are wildcard digits mismatch
                        --print('\t\t\tfound mismatch')
                        return false
                    end
                end
            end
        end
    end

    return true

end

local function findInstructionCost(phrase)
    --check if trivial solution

    --print('\nanalyzing phrase: '..table.concat(phrase))
    local wildCount = 0
    local locationOfFirstChar = 0
    for i, char in pairs(phrase) do
        if char == wildCard then
            wildCount = wildCount+1
        elseif locationOfFirstChar == 0 then
            locationOfFirstChar = i
        end
    end
    --print('\t\twild count: '..wildCount)

    if wildCount >= #phrase-1 then
        --print('\t\ttrival solution found')
        return 1
    end

    --do analysis, there is more than 1 character
    --print('\tfirst char is at: '..locationOfFirstChar)
    local continousFromFirstCount = 1
    for i = locationOfFirstChar+1, #phrase do
        if phrase[i] == wildCard then
            break
        else
            continousFromFirstCount = continousFromFirstCount + 1
        end
    end
    --print('\tcontinousFromFirstCount: '..continousFromFirstCount)

    --check if all are 1 letter
    local letter = ''
    local allAreSame = true
    for i = 1, #phrase do
        if phrase[i] == wildCard then
            --do nothing
        else
            if letter == '' then
                --print('set letter')
                letter = phrase[i]
            else
                if phrase[i] == letter then
                    --print('found same')
                else
                    allAreSame = false
                    break
                end
            end
        end
    end

    if allAreSame then
        --print('all are same')
        return 1
    end

    -- --check if all are continuous
    -- if continousFromFirstCount + wildCount == #phrase then
    --     --all are continuous, see if prior are divisible
    --     if (locationOfFirstChar-1) % continousFromFirstCount == 0 then
    --         print('\t\tis divisible cost is: '..continousFromFirstCount)
    --         return continousFromFirstCount
    --     end

    --     --all are continuous but not divisible
    -- end

     

    --not continuous, not trivial... try splitting into smaller subdivisions and comparing
    for splitLength = 1, #phrase do
        local splitPhrases = {}
        for i = 1, #phrase, splitLength+1 do
            if i+splitLength > #phrase then
                splitPhrases[#splitPhrases+1] = table.concat(phrase, "", i, #phrase)
                while #splitPhrases[1] > #splitPhrases[#splitPhrases] do
                    splitPhrases[#splitPhrases] = splitPhrases[#splitPhrases]..wildCard

                    --show what is in so far
                    for j,v in ipairs(splitPhrases) do
                        --print(v)
                    end
                    --print('adding more to end')
                    --local wait = read()
                end
            else
                splitPhrases[#splitPhrases+1] = table.concat(phrase, "", i, i+splitLength)
            end
        end

        --print
        for j,v in ipairs(splitPhrases) do
            --print(v)
        end

        if comparePhrases(splitPhrases) then
            --print('\t\tfound match at '..splitLength)
            return #splitPhrases[1]
        end
    end 
end

local totalCost = 0
for i,line in ipairs(data) do
    local cost = findInstructionCost(line)
    --print('cost is: '..cost)
    totalCost = totalCost+cost
end

print('total instruction cost: '..totalCost)

--part 2
--concatenate all entries
local singleLineData = table.concat(rawData)
local part2Data = {}

singleLineData:gsub(".",function(c) table.insert(part2Data,c) end)

print(part2Data[1])
local cost = findInstructionCost(part2Data)

print('part 2 instruction cost: '..cost)