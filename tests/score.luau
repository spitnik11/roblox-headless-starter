local Score = require("../src/Score")

local first, second = {}, {}
assert(Score.collect(first, 1), "First contact should count")
assert(not Score.collect(first, 1), "Repeated contact should be ignored")
assert(Score.collect(second, 1), "Players should have independent scores")
assert(Score.collect(first, 2) and Score.collect(first, 3), "Different stars should count")
print("PASS: first contact, duplicate contact, independent players, distinct stars")
