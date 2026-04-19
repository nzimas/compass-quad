# compass-quad

`compass-quad` is a quad-output adaptation of **Compass**, the command-based looper for monome norns originally written by [@olivier](https://llllllll.co/u/olivier), with contributions from `@justmat` and `@gonecaving`.

This version is tailored for a specific live hardware context:

- monome norns / norns Shield
- Behringer UMC404HD attached as a 4-in / 4-out interface
- live audio input on hardware inputs `1-2`
- dry live input monitored on outputs `1-2`
- manipulated softcut output routed to outputs `3-4`

## What Is Different From Compass

- adds a `Wiring` parameter for the quad routing mode
- adds a `Quad out level` parameter for outputs `3-4`
- adds guardrails against softcut random-position crashes
- adds a hidden safety floor when `Rate (slew)` is set to `0` to reduce clicks and pops

## Important Context

This script should be used together with a quad-capable norns JACK setup. In the environment this version was built for, the global `umc404hd_quad` mod also needed a routing fix so that the normal softcut path remained intact:

- `crone:output_3 -> softcut:input_1`
- `crone:output_4 -> softcut:input_2`

A reference copy of that patched mod is included at:

- [support/umc404hd_quad_mod.lua](support/umc404hd_quad_mod.lua)

Without the correct global routing context, `compass-quad` may appear to load but the manipulated signal on outputs `3-4` will not behave correctly.

## Included Files

- [compass-quad.lua](compass-quad.lua): the script
- [lib/arcify.lua](lib/arcify.lua): bundled dependency used by the script
- [support/umc404hd_quad_mod.lua](support/umc404hd_quad_mod.lua): reference global mod patch for the quad setup used here

## Original Compass

Original Compass thread and documentation:

- [llllllll.co/t/compass/25192](https://llllllll.co/t/compass/25192)
- [compass-manual.glitch.me](https://compass-manual.glitch.me/)

All credit for the original script concept and base implementation belongs to the original Compass authors. This repo contains a context-specific quad adaptation and routing work for one particular performance setup.
