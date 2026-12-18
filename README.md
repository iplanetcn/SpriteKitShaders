![Shader Demo](/spriteKitShadersDemo.gif?raw=true "Demo Gif")

# SpriteKit Shaders &amp; Geometry Demo

This demo app shows how **SKShader** and **SKWarpable** can be used to create a liquid effect for a simple 2D pool simulation. Particles from **SKEmitterNode** and falling leaves animated with SKAction are thrown in for fun. The purpose of this code is to provide an introduction to how fragment shaders can be easily used with SpriteKit.

## AI SDLC factory

This repo is a small **AI Software Factory** practice ground (`AGENTS.md`, `specs/`, `docs/`, `scripts/`, `.agents/`).

```bash
./scripts/agent_run.sh --task local ./scripts/verify.sh   # logs + retries
./scripts/review.sh                                       # structured review
```

- Phase 1: `specs/001-seeded-random/`
- Phase 2: `specs/002-leaf-hit-zone/` + agent harness
- Phase 3: `specs/003-demo-config-easing/` + `.agents/orchestration/`
- Workflows: `.agents/workflows/` · Tools: `.agents/tools/TOOLS.md`

```bash
./scripts/orchestrate.sh status 003
./scripts/evaluate.sh --project 003
```

## Related Article

Check out the short [YouTube video](https://www.youtube.com/watch?v=4VO97nosweA) or the related blog post here: [http://sound-of-silence.com/?article=20180806](http://sound-of-silence.com/?article=201808016)

## Author

**Matt Reagan** - Website: [http://sound-of-silence.com/](http://sound-of-silence.com/) - Twitter: [@hmblebee](https://twitter.com/hmblebee)

## License

Source code and related resources are Copyright (C) Matthew Reagan 2016. The source code is released under the [MIT License](https://opensource.org/licenses/MIT).
