---
name: project-postmortem
description: |
  Draft a blameless postmortem (retro, project review, lessons-learned
  write-up) for a finished or stalled project: the factual record (summary,
  background, timeline, impact) is drafted from sources, and the reflection
  sections are left for the user to write, with suggestions.
  Use when: the user asks for a postmortem, retro, project review or
  lessons-learned write-up for a project (not a production incident), or names
  sources to mine (chat history, meeting notes, tickets, pull requests) or
  reflection topics to cover.
  Do not use for a live incident timeline, a production-incident postmortem or
  a status report.
user-invocable: true
---

# /project-postmortem — Draft a blameless project postmortem

Produce a draft for human review, not a final record. The reader should be
able to check any claim against its source, and nobody named in it should feel
blamed. Section layout, reflection prompts and examples are in `references/`;
a blank outline is `references/template.md`.

**Who writes what.** The record sections (Summary, Background and scope,
Timeline, Impact, Technical gaps and bugs, Sources and open items) are
straightforward to generate, so draft them in full. The reflection sections
(What went well, What didn't go well, Where we got lucky), Lessons learned and
Action items belong to the user: working through them is how the user learns
from the project. Do not write their prose. Offer suggestions in each (see
step 4).

## Workflow

1. **Outline first.** Create the document from `references/template.md`
   before researching, so reviewers can watch it fill. Use the team's
   editable document system if one is connected.
2. **Gather evidence**, in this order, using whatever the team has connected
   (chat, meeting notes, ticket tracker, code host):
   1. Project channel history in full, including thread replies. Status
      updates are the best spine for the timeline.
   2. Meeting notes and transcripts for decisions, feedback sessions and
      retros. Search summaries first; read transcripts only for exact details.
   3. Tickets, by label and by umbrella ticket. Count them by state and list
      the blocked ones with the reason.
   4. Pull requests referenced from tickets or status updates. Record review
      wait times and merge states.
   5. Direct messages, only if the user asks. Use them for dates and project
      facts. Leave out personal, interpersonal and hiring content, and say so
      in the sources section.

   If a source cannot be reached, say so in the document and mark everything
   that depends on it as unverified.
3. **Draft the record sections.** Lead each with its point. Write the
   summary last so its numbers match the body. Leave its headline-factors
   sentence as a placeholder until the user has written What didn't go well.
4. **Leave the reflection sections to the user, with suggestions.** Under
   each of What went well, What didn't go well, Where we got lucky, Lessons
   learned and Action items, put a one-line prompt and a short **Suggestions
   (Claude)** list for the user to keep, edit or delete. A suggestion is one
   line: the observation, the dated and sourced fact behind it, and
   `[confirm]` where the record is thin. Use the prompts in
   `references/structure-and-factors.md`. Lesson and action-item suggestions
   name a practice and the entry it addresses; action-item suggestions carry
   no owner or date. Do not fill the sections themselves, and do not pre-write
   an entry from a suggestion.
5. **When the user has written their sections**, and asks, test each entry
   against the record: flag a claim the sources do not support, a sentence
   that blames, and a cause stated more firmly than the evidence allows.
   Point these out; leave the rewriting to the user unless asked.
6. **Run the verification pass** below, then hand over.

## Writing rules

- **Blameless.** Describe conditions, decisions and missing mechanisms, not
  individuals. Where two people held different views, state both as
  reasonable and name the missing piece (for example, no agreed priority
  order).
- **Evidence for every claim.** Each suggestion, and each entry the user
  asks you to check, needs at least one dated, sourced fact. If the only
  source is the user's own account, keep it and mark it `[confirm]`.
- **Calibrated claims.** Do not turn a correlation into a cause. Write
  "consistent with" when the record only suggests it. Remove a claim the
  sources do not support rather than softening it.
- **Verify numbers.** Recount ticket states from the data, check day counts
  against the dates, and do not mix up a ticket's filing date and completion
  date.
- **Mark gaps** with `[confirm]` inline, and collect every one in the
  open-items checklist.
- **No owners or dates in suggestions.** Who owns an action item and when it
  is due are the user's decisions. Add a target date only if the user writes
  one or the record states one.
- **Plain, direct prose.** Tables for timelines, gaps and action items;
  bullets only for parallel items.
- **Respect quote limits.** Paraphrase source text; never paste long passages
  from messages or meeting notes.

Suggestions and the user's entries follow the standard in
`references/examples.md`. Action-item suggestions address a named gap or
entry, and prefer practices (a kickoff checklist, code-ownership files, a
freshness alert on every data feed) over one-off fixes.

## Verification pass before handoff

1. Every number in the summary matches the body.
2. Every ticket and PR reference exists and is described correctly.
3. No sentence blames a person or guesses at motives.
4. Every `[confirm]` marker appears in the open-items checklist.
5. The sources section states what could not be read.
6. The reflection sections, Lessons learned and Action items contain only
   the user's text and labeled Suggestions (Claude) blocks.

## Delivery

Create the draft as an editable document so reviewers can comment inline.
Tell the user in one or two sentences what it contains, which sections are
theirs to write and how many suggestions you left in each, and what needs
confirming. Export to the team's document system only when the user says the
draft is ready for wider review.
