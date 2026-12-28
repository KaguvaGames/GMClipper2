/// @desc The page, its buttons, or the menu
if (page != undefined)
{
    if (clipper_is_ready()) page.scene();
    if (show != "") exit;
    draw_set_alpha(0.85);
    demo_round(-20, -20, DEMO_W + 40, 84, DEMO_BACK, 0); // the title bar, over the scene
    draw_set_alpha(1);
    page.draw();
    if (page != undefined)
    {
        demo_text(DEMO_W / 2, 14, page.title, DEMO_TEXT, 30, fa_center);
        if (demo_button(12, 8, 210, 50, "< Back to menu")) open_page("menu");
    }
    exit;
}
demo_text(DEMO_W / 2, 26, "GMClipper2", c_white, 64, fa_center);
demo_text(DEMO_W / 2, 118, "Cut, join, grow and fill 2D shapes in GameMaker, with Clipper2", DEMO_SOFT, 26, fa_center);
var _cards = [
    ["night", "Meteor night", "Craters in layered ground;\nwhat they cut loose falls", DEMO_HOT],
    ["terrain", "Destructible ground", "Blow craters into the ground,\nor build it up again", DEMO_HOT],
    ["fog", "Fog of war", "Scouts uncover the map;\nwhat they saw stays open", DEMO_COOL],
    ["offset", "Grow and shrink", "Corners, line ends and outlines:\nroads, borders, glows", DEMO_GOOD],
    ["boolean", "And, or, minus, xor", "Drag shapes and see the four\noperations, with triangles", DEMO_LILAC],
    ["speed", "Speed", "Measured on this device,\nagainst plain GML", DEMO_TEXT],
    ["tests", "Self-test", "Every function, wrong input,\ndamaged files and checksums", DEMO_SOFT]];
var _go = "";
for (var _i = 0; _i < 7; _i++)
{
    var _x = _i == 0 ? 360 : 70 + ((_i - 1) mod 2) * 580, _y = _i == 0 ? 160 : 288 + ((_i - 1) div 2) * 126;
    var _over = demo_mouse_in(_x, _y, 560, 116);
    if (_over) ui_next = true;
    demo_round(_x, _y, 560, 116, _over ? #2c3a55 : DEMO_PANEL, 24);
    demo_round(_x, _y + 22, 8, 72, _cards[_i][3], 6);
    demo_text(_x + 32, _y + 8, _cards[_i][1], c_white, 36);
    demo_text(_x + 32, _y + 50, _cards[_i][2], DEMO_SOFT, 21);
    if (demo_press(_over)) _go = _cards[_i][0];
}
var _ready = clipper_is_ready();
demo_text(DEMO_W / 2, 668, _ready ? $"{clipper_get_version()} with Clipper2 {clipper_library_version()} by Angus Johnson (Boost Software License)" : "One moment...", DEMO_SOFT, 20, fa_center);
if (_go != "" && _ready) open_page(_go);
