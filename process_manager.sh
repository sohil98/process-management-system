#!/bin/bash

LOG_FILE="process_log.txt"

clear
echo "=========================================="
echo "      PROCESS MANAGEMENT SYSTEM           "
echo "=========================================="

# Logging function
log_action() {
    echo "$(date) : $1" >> $LOG_FILE
}

# CPU Monitor & Auto Kill
auto_kill() {
    read -p "Enter CPU limit (%): " limit
    echo "Monitoring processes above $limit% CPU..."

    while true
    do
        ps -eo pid,comm,%cpu --sort=-%cpu | awk -v lim=$limit '
        NR>1 && $3>lim {
            print "Killing Process:", $2, "PID:", $1, "CPU:", $3"%"
            system("kill -9 " $1)
        }'
        sleep 5
    done
}

# Menu loop
while true
do
    echo ""
    echo "1. Show Running Processes"
    echo "2. Start Background Process"
    echo "3. Show Jobs"
    echo "4. Find PID"
    echo "5. Kill Process"
    echo "6. Monitor CPU & Memory"
    echo "7. Change Priority"
    echo "8. Auto Kill High CPU Process"
    echo "9. View Logs"
    echo "10. Exit"
    echo ""

    read -p "Enter choice: " choice

    case $choice in
        1)
            ps aux | head -20
            log_action "Viewed processes"
            ;;

        2)
            read -p "Enter command: " cmd
            $cmd &
            log_action "Started process: $cmd"
            ;;

        3)
            jobs
            log_action "Checked jobs"
            ;;

        4)
            read -p "Enter process name: " pname
            pidof $pname
            log_action "Searched PID: $pname"
            ;;

        5)
            read -p "Enter PID: " pid
            kill $pid
            log_action "Killed process PID: $pid"
            ;;

        6)
            top
            log_action "Monitored CPU & Memory"
            ;;

        7)
            read -p "Enter PID: " pid
            read -p "Enter priority (-20 to 19): " pr
            renice $pr -p $pid
            log_action "Changed priority PID $pid to $pr"
            ;;

        8)
            auto_kill
            ;;

        9)
            echo "------ LOG FILE ------"
            cat $LOG_FILE
            ;;

        10)
            echo "Exiting..."
            log_action "Exited system"
            break
            ;;

        *)
            echo "Invalid choice!"
            ;;
    esac
done
