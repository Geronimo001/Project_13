
# ============================================================
# Vivado 2022.2 - Project 13: FPGA Audio Project
# Board: Digilent Nexys 4 DDR
# FPGA: Artix-7 XC7A100T (xc7a100tcsg324-1)
# No simulation files or testbenches.
# ============================================================

# Project paths
set lab_dir [file dirname [file dirname [file normalize [info script]]]]
set project_name Project_13
set project_dir [file join $lab_dir build $project_name]
set project_file [file join $project_dir "${project_name}.xpr"]

# Source files
set rtl_files [list \
    [file join $lab_dir src project_13_top_module.v] \
    [file join $lab_dir src led_controller.v] \
    [file join $lab_dir src microphone_reader.v] \
    [file join $lab_dir src audio_pwm.v] \
    [file join $lab_dir src audio_mixer.v] \
    [file join $lab_dir src volume_control.v] \
    [file join $lab_dir src tone_generator.v] \
    [file join $lab_dir src microphone_vu_meter.v] \
]

# Constraints
set xdc_file [file join $lab_dir constraints Nexys-4-DDR-Master.xdc]

# Block ROM
set rom_xci [file join $lab_dir ip sine_rom.xci]
set coe_file [file join $lab_dir memory sine.coe]

# Check required files
set required_files [concat $rtl_files [list \
    $xdc_file \
    $rom_xci \
    $coe_file \
]]

foreach required_file $required_files {
    if {![file isfile $required_file]} {
        error "Required file is missing: $required_file"
    }
}

# ============================================================
# Create or open Vivado project
# ============================================================

if {[llength [get_projects -quiet]] > 0} {
    error "Please close the currently open Vivado project first."
}

if {[file exists $project_file]} {
    open_project $project_file
    puts "Opened existing project: $project_file"
} else {
    create_project $project_name $project_dir \
        -part xc7a100tcsg324-1

    set_property target_language Verilog [current_project]
    set_property default_lib xil_defaultlib [current_project]

    # Add RTL sources
    add_files -norecurse -fileset sources_1 $rtl_files

    # Add constraints
    add_files -norecurse -fileset constrs_1 [list $xdc_file]

    # Add Block Memory Generator IP
    add_files -norecurse -fileset sources_1 [list $rom_xci]

    # Set top module
    set_property top project_13_top_module \
        [get_filesets sources_1]

    update_compile_order -fileset sources_1

    puts "Created project: $project_file"
}

# ============================================================
# Configure Block ROM initialization file
# ============================================================

set rom_ip [get_ips -quiet sine_rom]

if {[llength $rom_ip] == 0} {
    error "Could not find sine_rom IP. Check the XCI filename and IP name."
}

# Enable ROM initialization
set_property -dict [list \
    CONFIG.Load_Init_File {true} \
    CONFIG.Coe_File $coe_file \
] $rom_ip

puts "ROM initialization file: $coe_file"

# Generate IP output products
generate_target all $rom_ip

export_ip_user_files -of_objects $rom_ip \
    -no_script -sync -force

# Update source compilation order
update_compile_order -fileset sources_1

puts "============================================================"
puts "Project setup completed successfully!"
puts "Project: $project_file"
puts "Top module: project_13_top_module"
puts "ROM: sine_rom"
puts "============================================================"

# ============================================================
# Optional: Synthesis, Implementation and Bitstream
# Uncomment these commands when ready.
# ============================================================

# launch_runs synth_1 -jobs 4
# wait_on_run synth_1

# launch_runs impl_1 -to_step write_bitstream -jobs 4
# wait_on_run impl_1
