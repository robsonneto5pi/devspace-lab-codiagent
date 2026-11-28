Prerequisites
Before you begin, ensure you have:

 An AI coding agent installed (e.g., Cline, Claude Code, or similar)
 A project repository where you want to add agent configuration
 Basic understanding of how your coding agent reads context/rules files
Step 1: Create the Coding Agent Repository
Create a dedicated repository (or directory) that serves as the coding agent's workspace for your project. This is not just a configuration folder — it's the agent's own repository where it stores its knowledge, tracks its work, and operates from.

Naming Convention
Use a descriptive name that links the repository to your project and identifies it as an agent repo:

Your Project	Agent Repository Name
my-webapp	my-webapp-code-agent
payment-service	payment-service-code-agent
data-pipeline	data-pipeline-code-agent
mobile-app	mobile-app-code-agent
The pattern is: <project-name>-code-agent

mkdir -p my-webapp-code-agent/rules
This my-webapp-code-agent/ directory is the coding agent's repository. It lives alongside your project and gives the agent a place to:

Store its operating rules (which you define)
Build and maintain its memory bank (which it creates)
Track tasks and work items (which it manages)
The agent will create memory-bank/ and tasks/ directories itself once you've defined rules that instruct it to do so. You only need to create the rules/ folder.

tip
Keep the coding agent repository separate from your main project code. It should be a separate Git repository. This separation keeps concerns clear: your project has its code, and the agent has its knowledge and operating context.

Step 2: Define Your Rules
Rules are Markdown files that tell the agent how to behave. They are the foundation of everything — the agent reads them at the start of every session and follows them throughout.

Why Rules Are Critical
Without rules, your agent is a blank slate every time. With rules:

The agent knows your project structure and conventions
It maintains persistent knowledge across sessions
It follows consistent workflows for complex tasks
It knows what standards to apply to its output
It can self-organize its work into trackable tasks
Rules Directory Structure
Create Markdown files with numeric prefixes that determine reading order:

rules/
├── 0200-memory-bank.md         # How the agent should manage its memory
├── 0300-task-definitions.md    # How the agent should structure tasks
├── 0500-code-instructions.md   # Coding standards and behavior rules
└── 9999-hook-after-read.md     # Actions to take after reading all rules
Rule Numbering Convention
The numeric prefix controls processing order. Lower numbers are read first:

Range	Category	Purpose
0100-0199	Context rules	How to read and understand project context
0200-0299	Memory bank rules	How to create, organize, and maintain the memory bank
0300-0399	Task rules	How to define, structure, and track tasks
0400-0599	Behavior rules	Coding standards, file editing rules, conventions
9000-9999	Hook rules	Post-read actions (e.g., "now read the memory bank")
Step 3: Write Your Core Rules
Here are the essential rules every code agent configuration should include:

Rule 1: Memory Bank Definition
This rule tells the agent how to create and maintain its persistent knowledge store.

File: rules/0200-memory-bank.md

# Memory Bank Structure

The Memory Bank is the agent's persistent knowledge store across sessions.
All memory bank files MUST be read at the start of EVERY task.

## Structure

The memory bank organizes knowledge in numbered section folders:

- **0100-context/** - Project context, goals, audience, functionality
- **0200-architecture/** - System architecture, tech stack, components
- **0300-use-cases/** - Workflows, operational procedures, common tasks
- **0400-domain-knowledge/** - Domain-specific concepts, business rules
- **0500-implementation-standards/** - Coding standards, patterns, conventions
- **0600-implementation-examples/** - Reference code examples and templates

## Folder and File Naming

- Section folders use 4-digit prefix: `0100-context/`, `0200-architecture/`
- Files use descriptive kebab-case names: `001-overview.md`, `api-patterns.md`
- All content in Markdown format

## Maintenance

Update memory bank files when:
1. Project architecture changes significantly
2. New patterns or standards are adopted
3. New workflows are established
4. When user requests with "update memory bank"

## Location

All memory bank files are located at `../memory-bank/` relative to this rules folder.
Rule 2: Task Definitions
This rule tells the agent how to structure and track its work.

File: rules/0300-task-definitions.md

# Task Definitions

Tasks provide structured tracking for complex work items.

## Folder Naming

Task folders follow this pattern: `yyyy-mm-dd-sequence`
- Example: `2026-05-29-001`, `2026-05-29-002`

## Required Files Per Task

Every task folder contains these files:

| File | Purpose |
|------|---------|
| `000-goal.md` | What needs to be accomplished |
| `010-analysis.md` | Requirements analysis |
| `020-implementation-standards.md` | Standards for this task |
| `030-plan.md` | Step-by-step execution plan |
| `050-execution.md` | Progress tracking |
| `999-status.md` | Status: TO_DO, IN_PROGRESS, DONE, or FAILED |

## Workflow

1. Create task folder with all required files
2. Set status to TO_DO
3. When starting work, set status to IN_PROGRESS
4. Track progress in 050-execution.md
5. When complete, set status to DONE

## Location

Tasks are stored at `../tasks/` relative to this rules folder.
Rule 3: Code Instructions
This rule defines coding behavior and file editing conventions.

File: rules/0500-code-instructions.md

# Code Instructions

## General Rules

- Follow existing code conventions in the project
- Always read relevant files before making changes
- Use consistent naming patterns throughout
- Include appropriate error handling
- Write clear comments for complex logic

## File Editing

- When a file contains `@AgentInstructions` in a comment block,
  follow those instructions when editing that file
- Preserve existing formatting and style
- Make minimal, focused changes
Rule 4: Hook After Read
This is the most important rule — it tells the agent what to do immediately after reading all rules.

File: rules/9999-hook-after-read.md

# Hook After Read

After reading all rules, perform these actions:

- READ ALL memory bank files at `../memory-bank/`
- Check for any IN_PROGRESS tasks in `../tasks/`
- If an IN_PROGRESS task exists, resume work on it
caution
The hook rule is what connects everything together. Without it, the agent reads the rules but doesn't automatically load its memory bank. Always include a hook rule.