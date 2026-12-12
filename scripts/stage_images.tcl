# Per-stage layout images of one ORFS run (OpenROAD, offscreen GUI).
#
#   env STAGE_ODB=<results>/3_place.odb STAGE=place OUT_DIR=<dir> PX=1600 \
#       QT_QPA_PLATFORM=offscreen openroad -no_init -no_splash -exit scripts/stage_images.tcl
#
# STAGE selects which views are saved:
#   floorplan  core area, rows, tap cells, PDN, IO pins
#   place_gp   global placement (cells overlapping, before legalisation)
#   place      detailed placement + placement density heat map
#   cts        clock nets and clock-tree buffers on top of the placement
#   grt        global routing congestion heat map
#   route      detailed routing (signal nets, power hidden)
#   final      final layout (all layers), plus a zoomed-in detail window
read_db $::env(STAGE_ODB)

set ::stage $::env(STAGE)
set ::out   $::env(OUT_DIR)
set ::px    [expr {[info exists ::env(PX)] ? $::env(PX) : 1600}]

proc view_reset {} {
  gui::clear_highlights -1
  gui::clear_selections
  gui::fit
  gui::set_display_controls "*" visible false
  gui::set_display_controls "Layers/*" visible true
  gui::set_display_controls "Nets/*" visible true
  gui::set_display_controls "Instances/*" visible true
  gui::set_display_controls "Shape Types/*" visible true
  gui::set_display_controls "Misc/Instances/*" visible false
  gui::set_display_controls "Misc/Instances/Pins" visible true
  gui::set_display_controls "Misc/Scale bar" visible true
  gui::set_display_controls "Misc/Detailed view" visible true
}

proc snap {name {area ""}} {
  set h [ord::dbu_to_microns [[[ord::get_db_block] getBBox] getDY]]
  set res [expr {double($h) / $::px}]
  set ext [expr {[info exists ::env(IMG_EXT)] ? $::env(IMG_EXT) : "png"}]
  set f $::out/stage_${name}.$ext
  if {$area eq ""} {
    save_image -resolution $res $f
  } else {
    set ah [expr {[lindex $area 3] - [lindex $area 1]}]
    save_image -resolution [expr {double($ah) / $::px}] -area $area $f
  }
  puts "\[stage_images\] $f"
}

proc no_routing {} {
  gui::set_display_controls "Shape Types/Routing/*" visible false
  gui::set_display_controls "Nets/Power" visible false
  gui::set_display_controls "Nets/Ground" visible false
}

proc views {} {
  view_reset
  switch $::stage {
    floorplan {
      gui::set_display_controls "Misc/Instances/Blockages" visible true
      snap 2_floorplan
    }
    place_gp {
      no_routing
      snap 3_3_place_gp
    }
    place {
      no_routing
      snap 3_place
      gui::set_display_controls "Heat Maps/Placement Density" visible true
      gui::set_heatmap Placement ShowLegend 1
      snap 3_place_density
    }
    cts {
      # clock nets are not routed yet: highlight the inserted clock buffers instead
      # (red) on top of the placement, and the flip-flops they drive (yellow)
      # (the 64 PEs show up as islands of logic ringed by their registers)
      no_routing
      select -name "*_DFF*" -type Inst -highlight 1
      select -name "clkbuf*" -type Inst -highlight 4
      snap 4_cts_clock_tree
    }
    grt {
      no_routing
      gui::set_display_controls "Nets/*" visible false
      gui::set_display_controls "Heat Maps/Routing Congestion" visible true
      gui::set_heatmap Routing ShowLegend 1
      snap 5_1_grt_congestion
    }
    route {
      gui::set_display_controls "Nets/Power" visible false
      gui::set_display_controls "Nets/Ground" visible false
      gui::set_display_controls "Instances/Physical/Fill cell" visible false
      snap 5_route
    }
    final {
      snap 6_final
      # zoomed detail: a 40 um x 40 um window at the core centre
      set c [[ord::get_db_block] getCoreArea]
      set cx [ord::dbu_to_microns [expr {([$c xMin] + [$c xMax]) / 2}]]
      set cy [ord::dbu_to_microns [expr {([$c yMin] + [$c yMax]) / 2}]]
      snap 6_final_detail [list [expr {$cx - 20}] [expr {$cy - 20}] [expr {$cx + 20}] [expr {$cy + 20}]]
    }
    default { error "unknown STAGE $::stage" }
  }
}

gui::show "views" false
