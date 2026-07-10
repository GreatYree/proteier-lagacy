Build a FlutterFlow app for an AI drug discovery orchestration platform called "Arcana".

## Product goal
Create a web/mobile dashboard that helps researchers go from Dry lab planning to Wet lab execution without heavy local computation.  
The app must orchestrate 4 agents and present outputs as workflows, artifacts, and validation reports.

## Core architecture to reflect in UI/UX
- Hermes (Project Initializer): Collect project brief, constraints, and external structure summary.
- Chiron (Methodology Strategist): Generate macro Dry/Wet strategy and funnel prediction.
- Thoth (Protocol Generator): Generate executable scripts, notebooks, and Wet lab SOPs.
- Minerva (Orchestrator & Validator): Orchestrate end-to-end pipeline, validate hallucination risk, approve final package.

## App information architecture
Create these main pages:
1) Login / Workspace Selection
2) Project List
3) New Project Wizard
4) Project Detail (tabbed)
   - Overview
   - Hermes Brief
   - Chiron Methodology
   - Thoth Protocol
   - Minerva Validation
   - Deliverables
5) Run Monitor (pipeline status, timeline, logs)
6) Artifact Viewer (scripts, notebook preview, SOP, PDF report)
7) Team Comments / Approval
8) Settings (API endpoint, model options, risk thresholds)

## New Project Wizard fields (Hermes input schema)
- project_name (text)
- target_name (text)
- modality (dropdown: small_molecule default)
- heavy_atom_limit (number)
- experiment_scale (dropdown: pilot / medium / large)
- desired_assays (multi-select: SPR, cell assay, etc.)
- timeline_weeks (number)
- budget_tier (dropdown)
- notes (long text)

Add validation and required-field checks.

## Pipeline behavior
- On submit, create pipeline run with status: queued -> running -> review -> approved / needs_revision
- Step cards for each agent with:
  - status badge
  - started_at / completed_at
  - output summary
  - "View details" action
- Minerva can send run back to specific agent with feedback.

## Data model (FlutterFlow backend schema)
Create collections/tables:
- users
- projects
- pipeline_runs
- agent_outputs
- artifacts
- validations
- comments
- approvals

Suggested key fields:
- projects: id, owner_id, project_name, target_name, modality, constraints_json, created_at
- pipeline_runs: id, project_id, status, current_agent, started_at, completed_at
- agent_outputs: id, run_id, agent_name, summary, structured_json, risk_score, version, created_at
- artifacts: id, run_id, type(script/notebook/sop/pdf), title, file_url, metadata_json
- validations: id, run_id, scientific_plausibility_score, hallucination_risk, reviewer_notes
- comments: id, run_id, author_id, text, created_at
- approvals: id, run_id, approved_by, decision, reason, created_at

## API integration requirements
Assume external backend base URL variable: ARCANA_API_BASE_URL.
Configure API calls:
- POST /api/v1/projects
- GET /api/v1/projects/{id}
- POST /api/v1/runs
- GET /api/v1/runs/{id}
- GET /api/v1/runs/{id}/agent-outputs
- GET /api/v1/runs/{id}/artifacts
- POST /api/v1/runs/{id}/review
- POST /api/v1/runs/{id}/approve
- POST /api/v1/runs/{id}/comments

Use JSON request/response models and map all key fields to FlutterFlow app state.

## UI design direction
- Professional biotech SaaS style
- Dark + light mode support
- Card-based pipeline board
- Agent identity colors/icons:
  - Hermes: blue
  - Chiron: purple
  - Thoth: amber
  - Minerva: emerald
- Emphasize readability for scientific text blocks and SOP sections.

## Critical widgets
- Stepper for 4-agent workflow
- Timeline widget for run events
- Risk score gauges
- Artifact table with filters (type, version, date)
- Markdown viewer for generated methodology/SOP
- PDF export/download button
- Compare versions (v1 vs v2 outputs)

## Roles and permissions
- Researcher: create projects, run pipeline, comment
- Reviewer: add validation notes, request revision
- Admin/PI: final approval, release deliverable package

## Output package screen
Show final approved bundle:
- Methodology blueprint
- Execution scripts
- Notebook links
- Wet lab SOP
- Validation summary
- Final downloadable PDF report

## Generation request
Generate:
1) page structure and navigation
2) backend schema
3) API call configurations
4) reusable components
5) sample local test data
6) action flows for create-run-review-approve lifecycle