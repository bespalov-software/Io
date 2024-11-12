Remember to update submodules recursively:
```
git submodule update --init --recursive
```

To generate include files, build the XKCP project first.
Then copy the generated headers into the `extra` folder.

For this build, the 'compact' target was used and only header files 
for that target.
