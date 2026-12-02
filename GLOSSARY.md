# Agent workflow skills

Skills that take a piece of work from idea, to plan, to implementation, keeping plans in files and side missions in GitHub issues so they survive across sessions and agents.

## Language

### Work

**Change**:
One coherent piece of software work (a new capability, processing step or data product, a fix, a migration) that is planned and delivered as a unit.
_Avoid_: feature (in geospatial and Earth-observation work it means a vector geometry or an ML input variable), story, epic

**Plan**:
The approved, staged description of one change, carrying every decision an implementer needs so nobody has to ask the user again.
_Avoid_: spec, PRD, design doc

**Stage**:
A numbered vertical slice of a plan that leaves the system working and testable, sized for one focused agent session.
_Avoid_: phase, step, task, ticket

**Blocker**:
A stage that must be done before another stage can start.
_Avoid_: dependency, prerequisite

**Deviation**:
A departure from a stage's written details (a file name, an approach) that leaves the plan's decisions, acceptance criteria and quality thresholds intact. Anything that breaks those calls for a re-plan instead.
_Avoid_: drift, plan change

**Re-plan**:
Updating an existing plan when its decisions no longer hold, keeping every stage's status.
_Avoid_: rewrite, new plan

**Side mission**:
Work found along the way that the current context doesn't need to solve: a bug, an enhancement or an idea.
_Avoid_: concept, backlog item, ticket

### Quality

**Test set**:
The small, fixed set of inputs (for example a few AOIs and dates covering the hard cases) that every stage of a change is checked on.
_Avoid_: sample data, fixtures

**Reference data**:
What an output is compared against to judge it right: labelled samples, in-situ measurements, a trusted product, or the current version.
_Avoid_: ground truth (unless it really is in-situ)

**Baseline**:
The measured quality of the current version on the test set, before a change alters it.

**Entry point**:
A script, command-line tool or DAG that starts a pipeline run.
_Avoid_: wrapper, main

**Test seam**:
A place where tests hook into the code to check a change: a function, a command, or a pipeline step's inputs and outputs.
_Avoid_: touch point

**Regression check**:
Running the same inputs through a test seam before and after a change and comparing the outputs, to show nothing changed except what the plan intends.
_Avoid_: golden test, snapshot test
