/// @desc The autotest's pictures. In a browser the test tool takes them: it waits for this line
if (show != "" && film_frames > 0 && film_frames mod (show == "quick" ? 80 : 2) == 0) surface_save(page.surfaces[4], "show/" + string_replace_all(string_format(film_frames div 2, 4, 0), " ", "0") + ".png");
if (shot == "") exit;
show_debug_message($"GCL: shot {shot} .");
if (os_browser == browser_not_a_browser) screen_save(game_save_id + $"gmclipper2_autotest_{shot}.png");
shot = "";
