# Font Garden Template

Font Garden Template is the starting point of a Font.Garden font project: a
font source repository in the Google Fonts layout, with the Font.Garden tools,
QA and agent instructions. The starter font contains .notdef, space and nonbreaking space.

The guide of the system is at https://font.garden/docs.

## Start a font

1. Create a repository from this template ("Use this template" on GitHub).
2. Install the tools and name the family:

   ```sh
   make setup
   make customize FAMILY="My Face" DESIGNER="Your Name" EMAIL=you@example.com
   ```

   `customize` renames the family in the sources, the documents and the file
   names. Then replace this section with a description of the font.
3. Add glyphs. Draw them in the UFO, or turn a specimen image into drafts
   with the task in
   [.agents/tasks/specimen-intake.md](.agents/tasks/specimen-intake.md).

For an existing font, follow the [existing-family update guide](https://font.garden/docs/start/#update-an-existing-family)
to adopt the tools and proof commands while keeping the family's sources and settings.

## Start from a specimen image with an agent

Give a coding agent (Claude Code, Codex or OMP) the image and this request:

> Create a font project from https://github.com/fontgarden/font-project-template
> for the specimen image at PATH. The family name is NAME, the designer is
> DESIGNER (EMAIL). The specimen is from ORIGIN. Clone the template into a new
> local folder, run `make setup` and `make customize`, then do the task in
> `.agents/tasks/specimen-intake.md`. Do not push or publish.

The agent needs `img2glyph`, `img2bez` and `img2ufo` on `PATH`:

```sh
cargo install --git https://github.com/fontgarden/img2glyph
cargo install --git https://github.com/fontgarden/img2bez img2bez
cargo install --git https://github.com/fontgarden/img2ufo
```

The result is a project with one purple draft for each glyph of the specimen,
a built font and a QA report. The designer then grades the drafts.

## Commands

| Command | Use |
| --- | --- |
| `make setup` | Create `.venv` and install the requirements and the pinned tools. |
| `make build` | Build the fonts into `fonts/` with fontc. |
| `make test` | Build, then check the repository and check the fonts with Fontspector. |
| `make index` | Refresh `output/index.html` from the proofs, specimen, images and animations already on disk. |
| `make formats` | List the formats, the canvases and the pages of the proof. `make proof PAGE="spacing kerning"`, `make specimen PAGE=words` and `make media FORMAT=videos` or `make media FORMAT=weight-axis CANVAS=landscape` make a part only. `make copy-format FORMAT=words` makes an intentional override. Use `.venv/bin/fgtools media --copy 002 --as myface-001` to keep both the shared study and a separate family version. |
| `make proofs` | Render the Print and Full proofs, each with and without the grid. Open `output/index.html` to review all four. |
| `make proof` | Render the original single PDF to `output/proof/proof.pdf`. |
| `make media` | Render the marketing media into `output/media/`. Use `make media-generic` for shared layouts or `make media-custom` for this family's layouts. |
| `make x-animation` | Render a family's optional DesignBot animation scripts. Set `ANIMATION=name` to run one script by filename without the `.rs` suffix. The index lists the finished MP4s from `output/x/`. |
| `make specimen` | Build, then write the print specimen to `output/specimen/`. |
| `make site` | Package the existing combined index and its files in `output/site/` for Pages. |
| `make release-site` | Render all proofs, specimen and media, then package the full release. |
| `make render GLYPHS="a n"` | Draw glyphs large for review, with the change since `main`. |
| `make runebender` | Open the sources in Runebender. |
| `make help` | All commands. |

After building fonts, use `make media NO_BUILD=1 FORMAT=002 CANVAS=portrait` to update just the portrait animation. The render targets refresh the same index. Family-owned proof pages and their assets can be listed in `documentation/media/brand.toml`. See the [proof and media guide](https://font.garden/docs/media/).

CI builds proofs and checks a portrait render on pushes and pull requests. A published release or a manual run with **Publish the complete site** selected regenerates the complete collection and publishes it on GitHub Pages. Turn Pages on once: Settings, Pages, Source "GitHub
Actions". No rendered file is tracked in Git.

## Method

The em is 1024 units and every point is on a 2-unit grid. Each glyph has a
mark color that gives its state: purple is a draft that the designer has not
reviewed, red, orange and yellow are grades, and green is approved. The
release target is every glyph green.

- [CONTEXT.md](CONTEXT.md) holds the design rules of the font, with the
  values that the tools check.
- [AGENTS.md](AGENTS.md) describes the loop of drafts, checks, grades and
  corrections, and the rules for work on the sources.

The tools are shared by all Font.Garden fonts and are in
[fgtools](https://github.com/fontgarden/fgtools), with the
command `fgtools`. AI tools help with code, documentation and draft glyphs.
The designer draws, reviews and approves the glyphs.

## License

The font is licensed under the [SIL Open Font License, Version 1.1](OFL.txt).
The copyright holders are in [AUTHORS.txt](AUTHORS.txt) and the contributors
in [CONTRIBUTORS.txt](CONTRIBUTORS.txt).
