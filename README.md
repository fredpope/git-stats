# Git Stats Script

A bash script to track your Git activity across multiple repositories with support for daily, weekly, and monthly statistics.

## Features

- **Multi-repository scanning**: Automatically scans all Git repositories in `~/Development/`
- **Multiple time periods**: Get stats for daily, weekly, or monthly periods
- **Detailed breakdowns**: See day-by-day or week-by-week breakdowns
- **Author filtering**: Only counts commits by "Fred Pope" (customizable)
- **Lines added/removed**: Tracks both lines added and removed across all repos

## Usage

```bash
# Get daily stats (default)
./git-stats.sh

# Get daily stats with 7-day breakdown
./git-stats.sh daily

# Get weekly stats with 4-week breakdown
./git-stats.sh weekly

# Get monthly stats
./git-stats.sh monthly

# Show help
./git-stats.sh help
```

## Output Examples

### Daily Stats
```
Total across all repos for the last daily - Added: 2339, Removed: 1286

=== Daily Breakdown (Last 7 Days) ===
2025-08-07 (Today): Added: 2339, Removed: 1286
2025-08-06: Added: 38725, Removed: 5152
2025-08-05: Added: 19844, Removed: 997
...
```

### Weekly Stats
```
Total across all repos for the last weekly - Added: 131832, Removed: 13136

=== Weekly Breakdown (Last 4 Weeks) ===
Week ending today (This week): Added: 131832, Removed: 13136
Week ending 2025-07-31: Added: 60070, Removed: 13376
Week ending 2025-07-24: Added: 88477, Removed: 4034
...
```

## Customization

To modify the script for your own use:

1. **Change the author name**: Edit line 25 in `git-stats.sh`:
   ```bash
   stats=$(git log --since="$since_arg" --author="Your Name" --pretty=tformat: --numstat | ...)
   ```

2. **Change the repository path**: Edit line 27 in `git-stats.sh`:
   ```bash
   for repo in ~/YourPath/*/; do
   ```

3. **Add more time periods**: Extend the case statement in the `get_stats()` function.

## Requirements

- macOS (uses macOS date syntax)
- Bash shell
- Git repositories in `~/Development/` directory

## Notes

- The script only counts repositories that have a `.git` directory
- Empty repositories or those without commits will show "fatal: your current branch 'main' does not have any commits yet" but won't affect the totals
- The script uses macOS date syntax (`-v` flag) and may need modification for Linux systems
