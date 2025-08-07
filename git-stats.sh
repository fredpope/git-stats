#!/bin/bash

# Default to daily stats if no argument provided
PERIOD=${1:-daily}

# Function to get git stats for a given time period
get_stats() {
    local period=$1
    local since_arg=""
    
    case $period in
        "daily"|"day")
            since_arg="midnight"
            ;;
        "weekly"|"week")
            since_arg="1 week ago"
            ;;
        "monthly"|"month")
            since_arg="1 month ago"
            ;;
        *)
            echo "Usage: $0 [daily|weekly|monthly]"
            echo "  daily (default): Stats since midnight"
            echo "  weekly: Stats for the last week"
            echo "  monthly: Stats for the last month"
            exit 1
            ;;
    esac
    
    local total_add=0
    local total_remove=0
    
    for repo in ~/Development/*/; do
        if [ -d "$repo/.git" ]; then
            echo "Checking $repo"
            cd "$repo"
            stats=$(git log --since="$since_arg" --author="Fred Pope" --pretty=tformat: --numstat | awk '{ add += $1; subs += $2 } END { print add " " subs }')
            if [ ! -z "$stats" ]; then
                add=$(echo $stats | cut -d' ' -f1)
                remove=$(echo $stats | cut -d' ' -f2)
                total_add=$((total_add + add))
                total_remove=$((total_remove + remove))
            fi
            cd - > /dev/null
        fi
    done
    
    echo "Total across all repos for the last $period - Added: $total_add, Removed: $total_remove"
}

# Function to show detailed daily stats for the last 7 days
show_daily_breakdown() {
    echo "=== Daily Breakdown (Last 7 Days) ==="
    for i in {0..6}; do
        # Use macOS date syntax
        date_arg=$(date -v-${i}d +%Y-%m-%d)
        
        local total_add=0
        local total_remove=0
        
        for repo in ~/Development/*/; do
            if [ -d "$repo/.git" ]; then
                cd "$repo"
                if [ $i -eq 0 ]; then
                    # For today, use since midnight
                    stats=$(git log --since="midnight" --author="Fred Pope" --pretty=tformat: --numstat | awk '{ add += $1; subs += $2 } END { print add " " subs }')
                else
                    # For other days, use the specific date
                    next_date=$(date -v-$((i-1))d +%Y-%m-%d)
                    stats=$(git log --since="$date_arg" --until="$next_date" --author="Fred Pope" --pretty=tformat: --numstat | awk '{ add += $1; subs += $2 } END { print add " " subs }')
                fi
                if [ ! -z "$stats" ]; then
                    add=$(echo $stats | cut -d' ' -f1)
                    remove=$(echo $stats | cut -d' ' -f2)
                    total_add=$((total_add + add))
                    total_remove=$((total_remove + remove))
                fi
                cd - > /dev/null
            fi
        done
        
        if [ $i -eq 0 ]; then
            echo "$date_arg (Today): Added: $total_add, Removed: $total_remove"
        else
            echo "$date_arg: Added: $total_add, Removed: $total_remove"
        fi
    done
}

# Function to show weekly breakdown for the last 4 weeks
show_weekly_breakdown() {
    echo "=== Weekly Breakdown (Last 4 Weeks) ==="
    for i in {0..3}; do
        local total_add=0
        local total_remove=0
        
        # Calculate the start and end of each week using macOS date syntax
        if [ $i -eq 0 ]; then
            # This week: from 7 days ago to now
            week_start=$(date -v-7d +%Y-%m-%d)
            week_end="now"
        else
            # Previous weeks: calculate proper week boundaries
            week_start=$(date -v-$(((i+1)*7))d +%Y-%m-%d)
            week_end=$(date -v-$((i*7))d +%Y-%m-%d)
        fi
        
        for repo in ~/Development/*/; do
            if [ -d "$repo/.git" ]; then
                cd "$repo"
                if [ "$week_end" = "now" ]; then
                    stats=$(git log --since="$week_start" --author="Fred Pope" --pretty=tformat: --numstat | awk '{ add += $1; subs += $2 } END { print add " " subs }')
                else
                    stats=$(git log --since="$week_start" --until="$week_end" --author="Fred Pope" --pretty=tformat: --numstat | awk '{ add += $1; subs += $2 } END { print add " " subs }')
                fi
                if [ ! -z "$stats" ]; then
                    add=$(echo $stats | cut -d' ' -f1)
                    remove=$(echo $stats | cut -d' ' -f2)
                    total_add=$((total_add + add))
                    total_remove=$((total_remove + remove))
                fi
                cd - > /dev/null
            fi
        done
        
        if [ $i -eq 0 ]; then
            echo "Week ending today (This week): Added: $total_add, Removed: $total_remove"
        else
            echo "Week ending $(date -v-$((i*7))d +%Y-%m-%d): Added: $total_add, Removed: $total_remove"
        fi
    done
}

# Main execution
case $PERIOD in
    "daily"|"day")
        get_stats "daily"
        echo
        show_daily_breakdown
        ;;
    "weekly"|"week")
        get_stats "weekly"
        echo
        show_weekly_breakdown
        ;;
    "monthly"|"month")
        get_stats "monthly"
        ;;
    *)
        echo "Usage: $0 [daily|weekly|monthly]"
        echo "  daily (default): Stats since midnight"
        echo "  weekly: Stats for the last week"
        echo "  monthly: Stats for the last month"
        exit 1
        ;;
esac