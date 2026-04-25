# Tcl script created by Tang Dynasty 6.3.0 193540

import_device dr1_90.db -package DR1M90GEG484 -speed 2
open_project {anlogic_sdr.al}
# Reset all syn/phy runs by default.
reset_runs { syn_1 }
# Launch all runs by default.
# Note that runs need to be reset first before launch.
launch_runs { syn_1 phy_1 } -jobs 2
# Waiting runs to finish one by one.
# Note that all launched runs before need to call this tcl command
wait_run syn_1 -quiet
wait_run phy_1 -quiet
save_best_bits
exit
