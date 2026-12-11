Quick note for anyone inspecing the comments. RussianStorm is Geordie Baksheeff's personal github account. He was accendently using that account when committing changes to the repo.

# Final Project for ECE 230L Fa26 Group 301
## Names
Geordie Baksheeff and Erick Beltran

# Summary
This project is a simple digital clock with a timer or stopwatch mode. The clock runs in one of the two modes and (currently) only tracks seconds. It has the ability to load in a custom time for the timer mode. The user also has the ability to switch the timer/stopwatch on or off with a simple switch, reset the counter to it's inital value.

We added minutes to both the timer and stopwatch. The timer loads minutes from sw[9:4]. We did modify the seven_segment_inf.v file for this. We are not sure if it works but we are copying the code format that was used.