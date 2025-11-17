## Overview

This pull request introduces the Neighborhood Planning Facilitator smart contract, a comprehensive participatory platform that enables communities to engage in democratic planning processes, manage infrastructure projects, and coordinate resident involvement in neighborhood development.

## Changes

### Neighborhood Planning Facilitator Contract

A complete Clarity smart contract implementing participatory planning and democratic decision-making:

**Resident Management**
- Resident registration with neighborhood assignment
- Verification system for authentic community members
- Participation score tracking to reward engagement
- Neighborhood-based organization

**Proposal System**
- Create planning proposals with detailed descriptions
- Category-based proposal organization (zoning, infrastructure, parks, etc.)
- Budget estimation for proposed projects
- Multi-stage proposal workflow (draft → active → approved/rejected → implemented)

**Democratic Voting**
- Vote on active planning proposals
- Weighted voting system for fair representation
- Duplicate vote prevention
- Time-bound voting periods
- Automatic proposal finalization based on vote outcomes

**Community Meetings**
- Schedule and organize planning meetings
- Meeting registration and attendance tracking
- Attendee count management
- Participation rewards for meeting attendance

**Infrastructure Project Management**
- Convert approved proposals into tracked projects
- Project milestone creation and tracking
- Budget allocation and expenditure monitoring
- Project status updates (planning → approved → in-progress → completed/cancelled)
- Milestone completion verification

**Community Engagement**
- Comment system for proposal feedback
- Participation score incentives
- Meeting attendance rewards
- Democratic consensus building

**Resource Management**
- Planning resource allocation by type
- Budget tracking (total, allocated, available)
- Owner-controlled resource distribution
- Quorum percentage configuration

## Technical Details

- **Contract Lines**: 545 lines of Clarity code
- **Data Structures**: 9 comprehensive maps for planning management
- **Public Functions**: 18 functions for complete platform interaction
- **Read-only Functions**: 13 query functions for data access
- **Error Handling**: 8 custom error types for precise error management
- **Status Systems**: Dual status tracking for proposals and projects

## Key Features

**Proposal Lifecycle**
1. Registered residents create proposals in draft status
2. Proposers activate proposals to begin voting
3. Verified residents vote during the voting period
4. Voting automatically finalizes after the period ends
5. Approved proposals can be converted to tracked projects

**Project Tracking**
1. Create projects from approved proposals
2. Add milestones with budget allocations
3. Mark milestones as completed
4. Track spending against budget
5. Update project status through completion

**Participation Incentives**
- +1 point for voting on proposals
- +2 points for attending meetings
- Participation scores visible to all community members

## Security Features

- Resident verification prevents fake accounts
- Duplicate vote prevention
- Vote weight validation
- Project manager authorization
- Meeting organizer controls
- Owner-only administrative functions
- Status validation for state transitions

## Testing

Contract passes Clarinet syntax validation with no errors.

## Impact

This contract empowers communities to:
- Democratically decide on neighborhood development
- Track infrastructure project progress transparently
- Reward and encourage resident participation
- Manage planning resources efficiently
- Build consensus on controversial issues
- Create accountability for project completion
