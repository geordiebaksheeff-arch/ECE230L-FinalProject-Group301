Quick note for anyone inspecting the comments. RussianStorm is Geordie Baksheeff's personal github account. He was accidentally using that account when committing changes to the repo.

# Final Project for ECE 230L Fa26 Group 301
## Names
Geordie Baksheeff and Erick Beltran

# Summary
This project is a simple digital clock with a timer or stopwatch mode. The clock runs in one of the two modes and (currently) only tracks seconds. It has the ability to load in a custom time for the timer mode. The user also has the ability to switch the timer/stopwatch on or off with a simple switch, reset the counter to it's initial value.

We added minutes to both the timer and stopwatch. The timer loads minutes from sw[9:4]. We did modify the seven_segment_inf.v file for this. These modifications are minimal and copy the functionality of how the seconds were displayed. The minutes system relies on a modulo reset signal from the seconds portion. This is forwarded to the enable of the minutes portion of the timer and stopwatch which then add/subtracts to the minutes. The minutes portion is a copy of the functionality of the seconds portion.
