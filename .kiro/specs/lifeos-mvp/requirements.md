# LifeOS MVP Requirements

## 1. Dashboard

### Requirement 1.1
The system shall display today's date and weekday.

### Requirement 1.2
The system shall display today's schedule entries
ordered by start time.

### Requirement 1.3
The system shall display tasks due today, using the
user's local calendar day, excluding archived tasks.

### Requirement 1.4
The system shall display habits scheduled for today.

### Requirement 1.5
The dashboard shall display progress based on
completed tasks and habits.

### Requirement 1.6
The dashboard shall show an appropriate empty
state when there is no schedule or task.

### Requirement 1.7
The dashboard shall provide a "View All Tasks" action
that opens the Tasks screen.

## 2. Task Management

### Requirement 2.1
The user shall be able to create a task.

### Requirement 2.2
The user shall be able to edit and archive a task.
Archiving shall not delete task data.

### Requirement 2.3
The user shall be able to set task priority
(low, medium, high).

### Requirement 2.4
The user shall be able to assign a task to an area.
Areas are free-form text. The app shall suggest
work, learning, coding, content, health and personal,
and shall allow custom areas.

### Requirement 2.5
The user shall be able to change task status
(todo, inProgress, done, archived) following the
allowed transitions in design.md section 6.3.

### Requirement 2.6
Task changes shall persist locally.

### Requirement 2.7
The system shall reject status changes that are not
allowed transitions and shall tell the user why.

### Requirement 2.8
The system shall record the completion time of a task
when it is marked done, and shall clear it when the task
is reopened.

### Requirement 2.9
The user shall be able to restore an archived task.
A restored task has status todo.

### Requirement 2.10
The system shall trim task titles and reject titles
that are empty after trimming or longer than 200 characters.

### Requirement 2.11
The system shall store task areas trimmed and in lowercase,
store an empty area as no area, and display areas in a
readable format.

### Requirement 2.12
The user shall be able to view all tasks on a dedicated
Tasks screen, create a task on `/tasks/new` and edit a task
on `/tasks/:id/edit`. The bottom navigation shall keep its
four tabs.

## 3. Schedule Management

### Requirement 3.1
The user shall be able to create weekly recurring events.

### Requirement 3.2
The user shall be able to create one-time events.

### Requirement 3.3
The user shall be able to edit and deactivate events.

### Requirement 3.4
The system shall display events in chronological order.

### Requirement 3.5
The system shall validate that end time is later
than start time.

## 4. Habit Tracking

### Requirement 4.1
The user shall be able to create and edit habits.

### Requirement 4.2
The user shall be able to select weekdays
for each habit.

### Requirement 4.3
The user shall be able to mark a habit completed
or skipped for a local calendar date.

### Requirement 4.4
The system shall prevent duplicate logs
for the same habit and date.

### Requirement 4.5
The system shall display habit history.

### Requirement 4.6
The system shall calculate weekly completion
from habit logs.

## 5. Weekly Review

### Requirement 5.1
The system shall calculate completed tasks
for a selected week, using each task's completion time.
Tasks completed before completion times were recorded
(no completion time) are not counted in any week.

### Requirement 5.2
The system shall calculate habit completion
for a selected week.

### Requirement 5.3
The user shall be able to write weekly notes.

### Requirement 5.4
Weekly review data shall persist locally.

## 6. Offline and Persistence

### Requirement 6.1
All MVP features shall work without internet.

### Requirement 6.2
Data shall remain available after app restart.

### Requirement 6.3
Database schema updates shall use migrations.
Migrations shall preserve existing user data and
shall not invent values for new columns.

### Requirement 6.4
The application shall not require user registration.

## 7. Quality Requirements

- The app shall support Android first.
- UI shall adapt to different screen sizes.
- Database operations shall not block the UI.
- Errors shall be handled gracefully and shown as
  understandable messages.
- Important user data shall not be silently discarded.
- Unexpected errors shall not be silently swallowed.
