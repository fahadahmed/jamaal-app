# Delivery framework

How a release of Jamaal is run, from an idea to "live". It is ordinary delivery governance (stages with gates, a RAID log, a work breakdown with estimates, change control, a weekly status) made small enough for one person: no committees, no RACI (the owner holds every role), no status decks, no timesheets. About **25 minutes a week** of overhead, and the point of it is one number: **do the hours planned fit the hours available?**

The plan itself is in [Upcoming releases](upcoming-releases); each release has a page under it ([1.1](releases/1.1), [1.2](releases/1.2)). The build-and-ship mechanics are in the [Release process](release-process) and the [Release day runbook](release-day-runbook). This page was set up in #507.

## Stages and gates

A release moves through five stages. A **gate** is a go/no-go check at the end of a stage: if a criterion fails, the release stays where it is, and the fix is a new issue or a new date, never a quiet pass.

```mermaid
flowchart LR
  C[Concept] --> D[Define]
  D -->|G1 Scope locked| B[Build]
  B -->|G2 Feature-complete| V[Verify]
  V -->|G3 Release candidate| R[Release]
  R -->|G4 Live| X[Close]
```

| Gate | Criteria (all of them) |
|---|---|
| **G1 Scope locked** | Docs-first is met: the schema, journeys, screens register and any ADR are written for everything in scope. Frames exist for every new screen. Every issue has an estimate and a priority. **The estimate fits the capacity** (see below). Open decisions for the release are decided. The release page is written. |
| **G2 Feature-complete** | Every *Must* issue is done to its "Done when". Unit and UI tests pass on `main`. The docs match the code (the docs check is green). Nothing new is added; changes go through change control. |
| **G3 Release candidate** | A `beta-<version>-<n>` build is in TestFlight and has been used on a real device for a normal week. The accessibility audit passes and the VoiceOver pass for new screens is done. If a model changed, the CloudKit schema is deployed to Production. The runbook's *Before anything* and *An update* checklists are green. |
| **G4 Live** | Approved and released. `CHANGELOG.md` has the date. Issues are closed and the milestone is closed. A GitHub Release exists for the tag. A ten-minute **retro** is written on the release page (what the estimates got wrong, what to change). |

**Definition of Ready** (an issue may be started): the objective is one sentence; the screens or frames it needs exist; the "Done when" list is written; it has an estimate in hours.

**Definition of Done** (an issue may be closed): its "Done when" list is ticked; tests added or changed; docs updated in the same PR (the page, the changelog line, the screens register if a screen changed); accessibility checked for anything visible.

## RAID and decisions

Risks, assumptions, issues (problems) and dependencies, plus decisions, are **GitHub issues with a label**, so they are in the same place as the work and show in the Project:

| Label | Use | Must have |
|---|---|---|
| `risk` | Something that might go wrong | A response (what you will do, or watch) and the gate it matters at |
| `assumption` | Something taken as true that should be checked | How and when it will be checked |
| `dependency` | Something outside the work that it waits on | What it waits for and by when |
| `problem` | A risk that has happened | The impact and the fix |
| `decision` | A choice to make | The options, a recommendation, and where it is recorded (an ADR if architectural) |

Each release page lists its RAID items. Review them at G1 and in every Friday status. A risk that has happened becomes a `problem`.

## Estimates and capacity

- Every issue is estimated in **hours** (a draft first, corrected after the first spike). Concepts may be *not sized*.
- **Capacity** is the hours really available: **10 to 20 hours a week**, planned at the middle (15) unless a week is known to be different. Hours available = weeks between the start and the target date × 15, with a low case at 10 and a high case at 20.
- **The check:** *drafted hours* against *available hours*. If drafted hours are above the midpoint, there is no slack, and that is a risk issue at once.
- **The rule for a slip** (from the plan): *if a release is not ready, move the date and keep the scope.* Decide the order of any cuts *before* a date is at risk, so it is not decided in a hurry.

## Change control

Anything that changes a release's scope or date after G1 is a **`change` issue**: what moves (scope, date or both), the hours it adds or removes, the risk it adds, and the decision. A change that alters the architecture or an earlier decision also gets an ADR. Nothing is added to a release silently.

## Cadence

| When | What | Time |
|---|---|---|
| **Monday** | Look at the *This week* board. Pull in **at most two** items to *In progress*. Check the next gate's criteria. | 15 min |
| **During the week** | Work through issue → branch → PR (the Git workflow in CLAUDE.md). No more than two things in progress. | |
| **Friday** | The **status report**: ask for it ("status") and it is drafted from the Project; set each release's RAG on the Project. | 10 min |
| **At each gate** | Run the gate checklist above and write the result on the release page. | |
| **After a release** | The retro, on the release page. | 10 min |

**Status report format** (kept short): for each active release, a **RAG** (green on plan; amber a risk to date or scope with a response; red the date will move or scope will change), hours done against the plan, what was done this week, what is next, and the top two RAID items. Status is also set on the Project (its *status update* has On track, At risk and Off track).

## The GitHub Project

One Project, **Jamaal roadmap** (user-level, linked to this repository), holds every issue.

| Field | Values |
|---|---|
| **Status** | Backlog, Ready, In progress, In review, Done |
| **Release** | 1.0.1, 1.1, 1.2, 1.3, 1.4, Later, Unassigned |
| **Stage** | Concept, Define, Build, Verify, Release, Close |
| **Type** | Feature, Decision, Risk, Task, Design, Docs |
| **Workstream** | Watch, Localisation, Calendar, Notes, Siri and widgets, Platform, Release |
| **Priority** | Must, Should, Could |
| **Estimate (h)** | number |
| **Gate** | G1, G2, G3, G4 |
| **RAG** | Green, Amber, Red |
| **Week** | a one-week iteration |
| **Target** | date (the milestone's due date), used by the Roadmap view |

Views: **Roadmap** (timeline by release), **This week** (board, filtered to the current week and the Status values), **By release** (table grouped by Release, with the hours summed: this is the capacity check), **RAID** (risks, assumptions, problems, dependencies and decisions) and **Backlog** (unassigned). GitHub's API cannot create views, so they are made in the browser: the steps are at the end of this page.

## Issue templates

`.github/ISSUE_TEMPLATE/` has four: **Feature** (objective, scope, done-when, estimate, stage, gate), **Decision** (options, recommendation, where recorded), **Risk** (RAID type, impact, response) and **Change** (what moves and its effect). Choose one when opening an issue.

## Setting up the views (once, in the browser)

1. Open the Project, then **+ New view** for each of the five below, and name it as shown.
2. **Roadmap:** layout *Roadmap*; set *Dates* to the **Target** field; group by **Release**; zoom to *Quarter*.
3. **This week:** layout *Board*; column field **Status**; filter `iteration:@current`; swimlane by **Release**.
4. **By release:** layout *Table*; group by **Release**; show **Estimate (h)**, **Priority**, **Stage**, **RAG**; turn on the *sum* of **Estimate (h)** in the group footer (the capacity check).
5. **RAID:** layout *Table*; filter `label:risk,assumption,dependency,problem,decision`; group by **Release**.
6. **Backlog:** layout *Table*; filter `no:milestone`; sort by **Priority**.
