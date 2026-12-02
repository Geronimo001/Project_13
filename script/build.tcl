
# ============================================================
# Project setup script
# Vivado 2022.2
# ============================================================

# Find the project root (the folder containing script/)
set script_dir [file dirname [file normalize [info script]]]
set lab_dir    [file dirname $script_dir]

# Project settings
set project_name "Project_13"
set project_dir  [file join $lab_dir build $project_name]
set project_file [file join $project_dir "${project_name}.xpr"]

# Source and support files
set src_dir  [file join $lab_dir src]
set xdc_file [file join $lab_dir constraints Nexys-4-DDR-Master.xdc]
set rom_xci  [file join $lab_dir ip sine_rom.xci]
set coe_file [file join $lab_dir memory sine.coe]

# FPGA part
set fpga_part "xc7a100tcsg324-1"

puts "============================================================"
puts "Project root: $lab_dir"
puts "Project directory: $project_dir"
puts "============================================================"

# ------------------------------------------------------------
# Check required files and folders
# ------------------------------------------------------------

foreach path [list $src_dir $xdc_file $rom_xci $coe_file] {
    if {![file exists $path]} {
        error "Required file or folder not found: $path"
    }
}

# ------------------------------------------------------------
# Create project
# ------------------------------------------------------------

file mkdir $project_dir

create_project $project_name $project_dir -part $fpga_part -force

# Set Verilog as the target language
set_property target_language Verilog [current_project]

# ------------------------------------------------------------
# Add RTL source files
# ------------------------------------------------------------

set rtl_files [glob -nocomplain -directory $src_dir *.v]

if {[llength $rtl_files] == 0} {
    error "No Verilog (.v) files found in $src_dir"
}

add_files -norecurse $rtl_files

# ------------------------------------------------------------
# Import ROM IP
# ------------------------------------------------------------

puts "Importing sine_rom IP..."

import_ip $rom_xci

# Find the imported IP
set rom_ip [get_ips -quiet sine_rom]

if {[llength $rom_ip] == 0} {
    error "Could not find imported IP: sine_rom"
}

# Configure ROM initialization file
set_property -dict [list \
    CONFIG.Load_Init_File {true} \
    CONFIG.Coe_File $coe_file \
] $rom_ip

# Generate IP output products
generate_target all $rom_ip

# Export IP user files
export_ip_user_files -of_objects $rom_ip -no_script -sync -force

# ------------------------------------------------------------
# Add constraints
# ------------------------------------------------------------

add_files -fileset constrs_1 -norecurse $xdc_file

# ------------------------------------------------------------
# Set top module
# ------------------------------------------------------------

set_property top project_13_top_module [current_fileset]

# Update compile order
update_compile_order -fileset sources_1

# ------------------------------------------------------------
# Save project
# ------------------------------------------------------------

puts "============================================================"
puts "Project setup completed successfully!"
puts "Project file: $project_file"
puts "============================================================"
