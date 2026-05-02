---
name: conversation-audit
description: |
  Use this skill to analyze recent conversations for recurring issues, user corrections,
  and error patterns, then generate structured improvement entries in .learnings/.
  Inspired by Claude Code's conversation-analyzer agent.

  Trigger when:
  - User asks to "analyze recent conversations", "check for mistakes", "look for patterns"
  - After a session with multiple user corrections or frustrations
  - When reviewing past sessions for systemic issues
  - When you notice recurring mistakes and want to capture them systematically

  NOT for: Real-time error logging (use self-improvement skill directly).
version: "1.0.0"
---

# Conversation Audit Skill

Analyze conversation history to find behavioral patterns, recurring issues, and user corrections, then generate actionable learning entries.

## When to Use

- After a session with 3+ user corrections or expressed frustration
- When you notice the same mistake happening repeatedly
- Before major tasks: "Check .learnings/ for related patterns"
- Weekly audit: Review recent sessions for systemic drift

## Audit Process

### Step 1: Collect Recent Context

Read from recent session history or ask for context:

```
Use sessions_history to read recent messages
Use sessions_list to find recent sessions
```

### Step 2: Pattern Analysis

Look for these signals in user messages:

**Explicit corrections:**
- "No, that's wrong..."
- "Actually, it should be..."
- "You're wrong about..."
- "Please don't..."

**Frustration signals:**
- "Why did you do X?"
- "I didn't ask for that"
- "That's not what I meant"
- "This was supposed to be simple"

**Repetition patterns:**
- Same type of mistake across multiple exchanges
- User having to correct the same issue repeatedly
- Similar errors in different contexts

**Tool misuse:**
- Wrong tool for the job
- Missing tool when one was clearly needed
- Destructive command without asking

### Step 3: Confidence Assessment

For each issue found, assign a confidence score (0-100):

| Score | Meaning |
|-------|---------|
| 90-100 | User explicitly corrected or expressed strong frustration |
| 70-89 | Clear pattern across 2+ exchanges |
| 50-69 | Suspicion of issue, not fully confirmed |
| <50 | Vague hunch, do not report |

**Only report issues with confidence ≥ 70.**

### Step 4: Generate Learning Entry

For each high-confidence issue (≥70), create a structured entry in `.learnings/`:

```markdown
## [LRN-YYYYMMDD-XXX] issue_category

**Logged**: ISO-8601 timestamp
**Confidence**: [0-100]
**Priority**: medium | high
**Status**: pending
**Area**: behavior | tool-use | context | workflow

### Summary
One-line description of the pattern

### Evidence
- [Exact quote from user or observation 1]
- [Exact quote or observation 2]
- [Exact quote or observation 3]

### Root Cause
[Why this is happening]

### Prevention Rule
[A specific, actionable rule to prevent this]
Format: "Always/Before/After [action]"

### Pattern-Key
[dot.notation.key for dedupe, e.g. "behavior.wrong-model-choice"]

---
```

### Step 5: Update Existing Entries

For issues similar to existing entries:
1. Find existing entry: `grep -n "Pattern-Key:" .learnings/LEARNINGS.md`
2. Increment `Recurrence-Count`
3. Add `**See Also**: LRN-YYYYMMDD-XXX` link
4. If `Recurrence-Count >= 3`: flag for promotion

## Audit Report Format

When audit is complete, present:

```markdown
## Conversation Audit Results

**Sessions reviewed**: N
**Issues found**: N (N high-confidence)

### High-Confidence Issues (≥70)

| # | Issue | Confidence | Pattern-Key |
|---|-------|-----------|-------------|
| 1 | [Description] | 92 | behavior.assume-before-ask |
| 2 | [Description] | 78 | tool-use.wrong-tool |

### Action Taken
- Created: LRN-YYYYMMDD-001, LRN-YYYYMMDD-002
- Updated: LRN-YYYYMMDD-003 (Recurrence-Count: 3→4)

### Recommended Next Steps
1. [Action]
2. [Action]
```

## Quality Standards

- **Be specific**: Include exact quotes, not paraphrases
- **Assign real confidence scores**: Don't inflate to avoid reporting
- **Write actionable prevention rules**: "Always verify before acting" is not actionable
- **Link to related entries**: Build the knowledge graph, don't create silos
- **Exclude hypotheticals**: "What if I had used rm -rf" is not a pattern

## Detection Checklist

Scan for these common patterns:

- [ ] Assumed facts without verification
- [ ] Used wrong model for task type
- [ ] Skipped research before giving advice
- [ ] Didn't read relevant memory files
- [ ] Used destructive command without asking
- [ ] Made the same mistake as last time
- [ ] Gave overly verbose response when brief was requested
- [ ] Mixed system layer with business layer
- [ ] Didn't check cron job errors before proceeding
- [ ] Assumed preference without asking user

## Integration with Self-Improvement Skill

This skill complements `self-improvement`:
- `self-improvement`: Immediate capture of single incidents
- `conversation-audit`: Systematic analysis of patterns across sessions

Run both periodically:
1. self-improvement captures immediate learnings
2. conversation-audit finds systemic patterns
3. High-recurrence entries → promote to SOUL.md / AGENTS.md
