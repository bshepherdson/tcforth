# GBA game engine


## Improvements list

Ideas and improvements I can make for better performance:

- Compile `DOVAR` words directly as literals for their PFAs
- Compile `DOES>` words as a literal PFA (as above) plus a `bl` direct to their `DOES>` code
