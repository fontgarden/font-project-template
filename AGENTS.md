# Agent guidance

Font Garden Template is an OFL font project in the Font.Garden layout,
intended for Google Fonts. The release target is every glyph green in every
master. The designer draws and approves. Agents draft named glyphs, build,
proof, measure and report.

## The files

| File | Content |
| --- | --- |
| `AGENTS.md` | How to work. This file. |
| [CONTEXT.md](CONTEXT.md) | The design: the description of the font, the idea and the numbered rules, with the values that the tools check in `toml` blocks. Runebender gives it to its agents. |
| [STATUS.md](STATUS.md) | Progress, written by `make status` from the mark colors. |
| [WORKLOG.md](WORKLOG.md) | The one record of work: short entries, newest first. |
| `Makefile` | The daily commands. `make help` lists them. |
| `sources/` | One UFO for each master, a designspace when there is more than one master, `sources/config.yaml` (the gftools builder recipe) and `sources/held-out-glyphs.toml` (cases of the drafting evaluation). A traced font has its specimen image in a `specimen` folder here. |
| [documentation/google-fonts.md](documentation/google-fonts.md) | The release: facts, QA, package and the Add Font issue. |
| `documentation/media/` | The specimens and the marketing media of this font. `brand.toml` has the colors and the texts. `formats.toml` (optional) gives a format a caption, an alternative text or other canvases. The layouts are the default formats of fgtools, on the lattice of the typeface; `fgtools media --copy <format>` copies one into `images/`, `carousels/` or `videos/` here, to change it for this font. `make media` renders into `output/media/`, and `make specimen` writes the print specimen to `output/specimen/`. |
| `.agents/tasks/` | Contracts for unattended runs: specimen intake, glyph drafts and accented letters. |

`CONTEXT.md` is the one design file. Do not state a design value or a design
rule in another file. Take direction from the designer, not from older reports or
records in the Git history.

## Tools

The source tools are in
[fgtools](https://github.com/fontgarden/fgtools), a shared
package with the command `fgtools`. `make setup` installs it, pinned to a
commit in `requirements.in` and `requirements.txt`, with the pinned fontc and
Fontspector binaries. `.venv/bin/fgtools --help` lists every command. Change
a general tool there, not here. A font can add its own Fontspector checks in
`sources/fontspector_checks.py`, which `make test` runs with the profile. The design checks need the `runebender`
command on `PATH`:

```sh
cargo install --locked --git https://github.com/fontgarden/runebender runebender
```

`.mcp.json` starts `runebender mcp --live` for the agent tools that read it,
for example OMP and Claude Code. It gives an agent the tools of the open
Runebender editor, so that the designer watches the drawing on the canvas (step 2 of
the work loop). A Runebender proposal is a `com.runebender.proposal.*` layer;
`make check-changes` lists it and does not fail on it.

The print proof and the marketing media need DesignBot. `make setup` compiles
it from the commit that fgtools pins, with the `cargo` command. Video also
needs `ffmpeg`.

The guide of the Font.Garden system is at https://font.garden/docs. Its
source is https://github.com/fontgarden/fontgarden.github.io. When you change
a command, a `make` target, a mark color, the layout or a workflow here,
update the chapter of the guide in the same session. The README of that
repository lists the chapter for each kind of change.

## Work loop

1. **Choose.** `make queue` ranks the glyphs that most composites wait on.
   The designer names the glyphs to work on.
2. **Draft.** Read all of `CONTEXT.md`. When the designer gives a picture of
   another font as an example, first run `.venv/bin/fgtools measure-picture`
   on it, and report the sizes and strokes of the glyph as ratios of the
   related letter of the same picture. Draw to these ratios: a number from
   the example is stronger evidence than an impression of it.
   Draw where the designer can watch:
   - If Runebender has this project open (the MCP tool `editor_sessions`
     lists a session), draw in the editor. Connect with `editor_connect`,
     show the glyph with `editor_open_glyph`, and make each edit with
     `agent_apply`, with `authorization: user-approved` because the designer named
     the glyph. Make one step in each call, for example one stroke or one
     curve, so that each step shows on the canvas and is one undo step. Do
     not save: the designer saves the font or undoes the steps. After the save,
     mark the glyph purple.
   - If Runebender is not open, edit the GLIF files and mark the glyph purple.
   - If the designer asks for a proposal, send it with `propose_edits`. Never
     write a `com.runebender.proposal.*` layer by hand: the editor cannot
     apply it.
   Where an edit is a calculation, use `fgtools edit` and do not type the
   coordinates: it moves an edge, sets the sidebearings or makes a mirrored
   copy, and a second run changes nothing. It writes the files, so use it
   only when the editor has no unsaved changes.
3. **Look and check.** Run `.venv/bin/fgtools render "<glyphs>"` before and
   after every edit, and read the picture. It reads the files, so for unsaved
   edits in the editor use the MCP tool `review_proof`, which draws the live
   glyph beside the reference fonts. The picture of `fgtools render` shows
   the change, the filled glyph, its points, the green glyphs of the same construction (`--beside`) and the
   reference fonts. Under the glyph is the glyph in a block of text, sharp
   and blurred, beside the same block in a reference font, with its color as
   a number: in the blurred block a glyph that is too heavy is a dark spot,
   and a glyph that is too light is a hole. Review the draft against each
   rule of `CONTEXT.md` by number. Run `make check-design GLYPHS="..."` and `make check-changes`,
   and correct the findings.
4. **Second review.** Before a draft goes to the designer, a second agent reviews
   it. It gets the picture of `fgtools render`, `CONTEXT.md` and the glyph
   names, and not the notes of the agent that drew. It gives each glyph in
   each master the verdict `pass`, or `fault` with the rule number and the
   place. The first agent corrects each fault and asks again, at most three
   times. A fault that remains goes into the report. A harness without
   subagents does the review in a new session.
5. **Build and compare.** Run `make build`, then `make diff`. It builds main
   and the working tree and compares them with diffenator3. Every changed
   glyph, word, table or language result must be one that the edit explains.
   Look at the glyph in words at 400, 550 and 700, with the marks, joining
   forms and composites that use it (`make proof-web` or Runebender).
6. **Review.** The designer grades the glyph. The review commit changes the purple
   mark to red (broken), orange (better), yellow (close) or green.
7. **Learn.** When the designer asks, run `.venv/bin/fgtools corrections`. It lists
   the reviews in which the designer changed a purple draft and that no file or commit
   message cites yet. Propose one change for each, and cite the review
   commit:

| The correction shows | Change |
| --- | --- |
| a mistake that a script can find | a value in a `toml` block of `CONTEXT.md`, or a check in fgtools |
| a principle of the design, or a decision about one glyph | a rule in `CONTEXT.md`, with "Seen in" and the commit |
| a decision that a drafting method has to learn | a case in `sources/held-out-glyphs.toml`, with a comment |

The designer approves or rejects each change. One correction is not a rule. When the
same mistake occurs again, add the glyph and the commit to the existing rule.

The checks are a filter. They do not measure quality, and a pass is not
approval: the checks also flag some approved green drawings. Command success
is not visual review. Report each visible fault, for example a swollen join
or a pinched counter, even when every check passes.

## Source rules

- Draw or redraw only glyphs the designer names, in the masters the
  designer names.
- A request to clean up a glyph, or to make it "more X", is the smallest
  change to the current drawing, usually handle edits. It is not a new design.
- Green contour glyphs are frozen. The designer approves contour glyphs. Mark new AI
  drawing purple. Only green glyphs are references and training data.
- A change to a component donor also changes every glyph that uses it. Do not
  change a donor that a green glyph uses.
- A composite that `fgtools check-design --ready` lists can be marked green.
- Keep contour, point and component structure the same in every master.
  `.venv/bin/fgtools lint-glifs` checks it.
- Edit GLIF XML and plists surgically in the existing style (tabs, double
  quotes, no space before `/>`). Never call whole-UFO `font.save()`.
- In a GLIF, a point without a `type` is an off-curve point. To change the
  left sidebearing, move every point and component by the same amount. To
  change the right sidebearing, change the advance only.
- Register new glyphs in `contents.plist` and `public.glyphOrder` in every
  master.
- Trace only from raster images. Do not copy outlines from a digital font
  file, and do not give a traced font the name of the original typeface.
- Files that people edit use TOML with comments. JSON is only for data that
  a program writes. `sources/config.yaml` is YAML because gftools requires it.

## Proofs

- For family review, run `make proofs` after the source changes, then open
  `output/index.html`. Use `make index` to refresh the page from existing
  renders. Check Print and Full with and without the
  grid. Keep the Print Proof generic. Use the existing review index.
- Use the same em size, origin and baseline for every font in a comparison.
- A proof is valid only for the sources it was built from. Do not reuse a
  proof after an edit. For a "before" state, build a known revision in a
  separate checkout.
- `fgtools check-changes --glyphs "..." --proof <directory>` draws Runebender
  proof sheets of changed glyphs, before and after.

## Unattended tasks

A task contract in `.agents/tasks/` gives the goal, the acceptance checks,
the constraints and the form of the report. Run a contract in a separate
checkout, on its own branch, for example with OMP:

```sh
git worktree add ../font-project-template-run main
cd ../font-project-template-run
mkdir .omp && ln -s ../AGENTS.md .omp/RULES.md
omp -p --wait-async --max-time 60m \
  "Do the task in .agents/tasks/glyph-drafts.md for: acute caron circumflex, Regular."
```

The link gives the subagents of OMP these rules: OMP gives them
`.omp/RULES.md` and not this file. Git ignores `.omp/`, as it ignores the
files of every single agent tool. After any agent edits glyphs, run `make check-changes`. It fails
when a green glyph changed, or when the contours of a glyph changed and it is
not purple.

## What belongs in the repository

The repository holds sources and the documents in the table above.

- `WORKLOG.md` is the one record of work. Read it when you start. Add a
  short entry when you stop: what changed and what is open. Put the newest
  date first.
- Do not add handoffs, receipts, reports, plans, audits or dated documents.
  `WORKLOG.md` does not hold drafts or corrections: the draft commit and
  the review commit are the record of a decision.
- Do not add a document. Extend the one in the table that covers the subject.
  A fact is stated in one file only.
- Generated output goes to `output/`, which Git ignores. A tracked file has at
  most 500 KB, because a file stays in every clone of the history. A specimen
  scan can be larger.
- `fgtools check-repository` (in `make test`) fails when a tracked file has
  no place in the layout of Font.Garden projects, or when a document names a
  file or a `make` target that does not exist.
- Commit and push only when the designer asks. Commit messages are plain,
  with no agent credit or trailers.
