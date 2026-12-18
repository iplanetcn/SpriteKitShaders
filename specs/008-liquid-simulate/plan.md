# Plan 008 — LiquidSimulate interactive cups

## Approach

1. **Particle fluid (LiquidKit / Magnum APIC spirit)**: water is many circular `SKPhysicsBody` particles under gravity, not a flat fill sprite.
2. **Metaball look (LiquidKit)**: particles live under an `SKEffectNode` with a custom `CIFilter` (black pad → Gaussian blur → luminance threshold → tint), so nearby beads fuse into a liquid mass.
3. **Cup containment**: each `CupNode` has an open-top edge-chain wall; a rim **lid** edge stays active until `|tilt| > overflowThreshold`, then particles can spill (physics pour).
4. **Pour between cups**: shared world fluid layer; spilled particles fall under gravity into the peer cup’s collider when cups are close.
5. **Inspector mapping**: fill ↔ particle counts; viscosity ↔ linear damping; wave amp/freq ↔ splash / surface disturbance impulses (WaterJoint-style tension/damping inspiration); color/alpha/blur on the metaball filter; pour speed ↔ extra rim ejection impulse.
6. Unit-test pure helpers (fill↔count, damping maps, containment, lid open); verify with agent harness.

## Design notes

- References: [LiquidKit](https://github.com/kevinhartman/LiquidKit), [Devpost fluid sim](https://ritios.devpost.com/submissions/20581-spritekit-fluid-simulation), [spritekit-water-node](https://github.com/eleev/spritekit-water-node), [Magnum APIC 2D](https://doc.magnum.graphics/magnum/examples-fluidsimulation2d.html).
- One shared `LiquidEffectNode` for all particles so pour streams metaball-merge.
- Remove off-screen particles (LiquidKit lag caveat).
- ⌥-drag tilts; primary drag moves; walls are static edge bodies that transform with the cup.

## Out of scope this iteration

- Full APIC pressure Poisson solver / SPH neighbor grids.
- Vendoring LiquidKit ObjC sources (reimplemented in Swift for this demo).
