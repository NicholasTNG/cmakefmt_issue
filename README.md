# Reproduction sorting issue

## Issue

The aim is to sort arguments to CMake functions that have no keywords via cmakefmt. We use [`add_executable`](https://cmake.org/cmake/help/latest/command/add_executable.html) as an example. This is implicitly not supported according to the docs (they always talk about sorting keyword sections), but somewhat supported in practice.

In short: The flags of such functions behave like keywords (though this is not how CMake would see them). This means

- Without Flags nothing is sorted.
- With Flags, the arguments after each Flag are sorted among themselves

The definition of `add_executable` in [`src/spec/builtins.yaml`](https://github.com/cmakefmt/cmakefmt/blob/b69666b9e92e8712348cefe55f0a40fb4dbe418b/src/spec/builtins.yaml#L90-L97) is

```
  add_executable:
    pargs: "2+"
    flags:
      - WIN32
      - MACOSX_BUNDLE
      - EXCLUDE_FROM_ALL
      - IMPORTED
      - ALIAS
```

Since the flags are defined as flags and not as keywords there doesn't seem to be a way to enable sorting for `add_executable` without providing `autosort: true` globally (just adding a `sorting: true` entry gives a parsing error).

It would be nice to have the possibility to sort commands without keyword arguments. I think this should have the following properties (but I am no expert in CMake):

- A certain number of arguments from the start can be marked as fixed (since the position of the first argument for `add_executable` may not change).
- All flags are added after this start section, either sorted alphabetically, according to their order in the flags' definition, or kept in existing relative order.
- After that all remaining positional arguments are added as expected.

This should be correct behavior for `add_executable` and `add_library`, but if this would break other commands, than that is of course not possible.

Regardless of if there is a general way of doing this, it should be possible to enable sorting for such commands without providing `autosort: true`.

## This Repo

We have a `Makefile` that generates for all combinations of configs and `CMakeLists.txt` the diffs that `cmakefmt` would produce if applied to that `CMakeLists.txt` with that config. Just run `make` to generate all that I have provided.

We have configs with

- no content: `.cmakefmt_empty.txt`
- just `enablesort: true` : `.cmakefmt_empty.txt`
- also `autosort: true` : `.cmakefmt_autosort.txt`

We have `CMakeLists.txt` with

- no flags: `CMakeLists_NoFlags.txt`
- one flag: `CMakeLists_OneFlag.txt`
- multiple flags: `CMakeLists_MultiFlags.txt`
