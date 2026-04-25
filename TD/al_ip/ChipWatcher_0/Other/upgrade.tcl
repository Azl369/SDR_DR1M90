#! /usr/bin/tclsh

proc report_ip_status { current_ip_version original_ip_version upgrade_result current_part recommended_part } {

    set $current_ip_version [string trim $current_ip_version]
    set recommend_version "1.1.0"
    set recommend_version_list [split $recommend_version "."]
    set current_ip_version_list [split $current_ip_version "."]

    if {[lindex $recommend_version_list 0] != [lindex $current_ip_version_list 0]} {
        set IP_Status 0
        set Recommendation 0
		set Upgradable 1
		set Lock 1
    } elseif {[lindex $recommend_version_list 1] != [lindex $current_ip_version_list 1]} {
        set IP_Status 1
        set Recommendation 0
		set Upgradable 1
		set Lock 1
    } elseif {[lindex $recommend_version_list 2] != [lindex $current_ip_version_list 2]} {
        set IP_Status 2
        set Recommendation 0
		set Upgradable 1
		set Lock 1
    } else {
        set IP_Status 4
        set Recommendation 2
        set Upgradable 0
        set Lock 0
    }

    return [list $IP_Status $Recommendation $Lock $Upgradable]
}

proc upgrade_ip	{param_txt_path port_txt_path current_ip_version } {

	set found_params {}
	set found_ports {}
	set missing_params {}
	set missing_ports {}
	set required_params {
		Capture_Control {Capture_Control : 0 : U : En :  :  : }
		AL_ITF {AL_ITF : 0 : G : En :  :  : }
		Tri_Out_Port {Tri_Out_Port : 0 : U : En :  :  : }
		Tri_In_Port {Tri_In_Port : 0 : U : En :  :  : }
		Bit_Edge_Tri {Bit_Edge_Tri : 0 : U : En :  :  : }
		Same_Num_All {Same_Num_All : 0 : U : En :  :  : }
		Num_Of_Com {Num_Of_Com : 1 : U : Dis : 1;;2;;3;;4;;5;;6;;7;;8;;9;;10;;11;;12;;13;;14;;15;;16 :  : }
		Probe_Num {Probe_Num : 16 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 : G : En :  :  : }
	}
	set required_ports {
		trig_out {trig_out; 1}
		trig_out_ack {trig_out_ack; 1}
		trig_in {trig_in; 0}
		trig_in_ack {trig_in_ack; 0}
	}

    if {([file exists $param_txt_path] == 0) || ([file exists $port_txt_path] == 0)} {
        puts "param_txt_path or port_txt_path is not exists, upgrade exit"
        return 0
    } else {
        puts "param_txt_path and port_txt_path is exists !!!!"
        set param_con [open "$param_txt_path" r ] 
        set port_con  [open "$port_txt_path" r ]
    }
	
	for {set i 0} {$i < 256} {incr i} {
		set key [format "Probe%d_Num" $i]
		set value [format "Probe%d_Num : 1 : U : Dis :  : 1 : 16" $i]
		dict set required_params $key $value
	}

    while {[gets $param_con line] >= 0} {
		set parameter_id [string trim [lindex [split $line ":"] 0]]
		if {$parameter_id ne ""} {
			lappend found_params $parameter_id
		}
        #puts "parameter id : $parameter_id"
    }
	close $param_con

	foreach param_name $required_params {
		if {$param_name ni $found_params} {
			lappend missing_params $param_name
		}
	}
	#puts "missing params : $missing_params"

	if {[llength $missing_params] > 0} {
		set fout [open $param_txt_path a]
		foreach param_name $missing_params {
			if {[dict exists $required_params $param_name]} {
				set insert_line [dict get $required_params $param_name]
				puts $fout $insert_line
			}
		}
		close $fout
	}
	
	#ports 
	while {[gets $port_con line] >= 0} {
		set port_id [string trim [lindex [split $line ";"] 0]]
		if {$port_id ne ""} {
			lappend found_ports $port_id
		}
        #puts "ports id : $port_id"
    }
	close $port_con

	foreach port_name $required_ports {
		if {$port_name ni $found_ports} {
			lappend missing_ports $port_name
		}
	}
	puts "missing ports : $missing_ports"

	if {[llength $missing_ports] > 0} {
		set fout [open $port_txt_path a]
        puts $fout " "
		foreach port_name $missing_ports {
			if {[dict exists $required_ports $port_name]} {
				set insert_line [dict get $required_ports $port_name]
				puts $fout $insert_line
			}
		}
		close $fout
	}
    return 1 
}
