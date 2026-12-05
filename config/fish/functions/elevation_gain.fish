function elevation_gain --description "Elevation gain in meters from distance in km and grade in percent"
    if test (count $argv) -ne 2
        echo "Usage: elevation_gain <distance_in_kilometers> <grade_in_percent>" >&2
        return 1
    end

    set -l distance_in_kilometers $argv[1]
    set -l grade_in_percent $argv[2]
    set -l gain_in_meters (math "round($distance_in_kilometers * 1000 * $grade_in_percent / 100)"); or return 1

    echo "$gain_in_meters m"
end
