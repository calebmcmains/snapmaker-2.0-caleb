/* 
MAIN BRANCH IS  Nuno Vaz Oliveira ORIGINAL .CPS FILE CONTENTS
CALEB-EDITS IS Caleb McMains CHANGES TO TRY AND SOLVE A FEW ISSUE HE WAS HAVING
 */

/* POST LICENSE, SOURCE, INFORMATION, DESCRIPTION, VERSION HISTORY

    LICENSE: This file is distributed under GNU General Public License v3.0

    SOURCE: This file is publicly available at GitHub: https://github.com/nunorvoliveira/snapmaker-2.0
    
    Fusion 360 post processor configuration file for Snapmaker 2.0 (Marlin flavor)

    Created by Nuno Vaz Oliveira to overcome problems and difficulties from Snapmaker post processor

    VERSION HISTORY
    ===============
    20261207.2  (Caleb McMains)
     - ACTION_PAUSE_RAISE_Z now raises Z to 100mm above work zero in work coordinates (was G53 machine coordinates,
       where the height depended on the machine setup and could be below the tool). It never moves Z down: if the
       tool is already higher, it stays there. Replaced ACTION_PAUSE_RAISE_Z_POSITION with two separate settings,
       PAUSE_RAISE_Z_POSITION and END_OF_PROGRAM_Z_POSITION.
     - G0 moves now include a feed rate (the "Custom feed rate when retracted" value). Snapmaker runs G0 at the last
       feed rate used, so rapids were running at the cutting feed. Applies in all three rapid feed rate modes.
     - The header's min/max X, Y and Z now come from the moves actually written to the file (tool center, like
       Luban), instead of the first operation's model surface, the pause height and the Bottom height setting.
     - work_speed in the header is the highest cutting feed across all operations (was the first operation only).
       jog_speed is always the "Custom feed rate when retracted" value.
     - The spindle comment shows the clamped RPM actually sent, and notes when the tool asked for a speed outside
       the machine's range.
     - Cleanups: spindle and dwell settings are numbers instead of text, simplified the machining time code, removed
       the unused retracted flag and findMinZ, and fixed typos (Estimated, Contributor, Select).
    
    20261207.1  (Caleb McMains)
     - Header now writes the real file_total_lines value. Output is buffered and the lines are counted at the end of
       the post, so the count no longer needs to be added by hand after exporting.
     - Fixed two misspelled command names in onCommand (COMMAND_CHANGE_PALLET, COMMAND_ORIENTATE_SPINDLE) that
       would make the post fail on Manual NC commands such as Stop or Optional Stop.

    20251018.1  (Caleb McMains)
     - Added CONTRIBUTOR_NAME. The contributor now appears in the Fusion 360 post description, the legal text and the
       "Post-Processor" comments in the output file.

    20230924.1  (Caleb McMains)
     - Added a Snapmaker Luban style header (new "Write snapmaker header" option): header type, toolhead, machine,
       g-code flavor, estimated time, X/Y/Z min and max, work speed, jog speed and work size.
     - min_z in the header is the lowest bottom height across all operations, not just the first one.
     - Added estimated machining time per operation and in total (new "Write machining times" option).
     - The tool description is written under the operation name at the start of each operation.
     - The default rapid feed rate mode is now "1 -> Use custom feed rate" at 2000mm/min (was "0 -> Don't change" at
       6000mm/min), because the Snapmaker was not recognizing rapid moves.
     - Added ACTION_PAUSE_RAISE_Z_POSITION (set to 100) and used it for the ACTION_PAUSE_RAISE_Z height, which was
       334, and for a new Z raise at the end of the program.
     - Comments are no longer stripped of ( and ) characters.

    20230108.1
     - Minor cosmetic updates

    20230104.1
     - Changed order of operations. Now, the spin up operation takes place only after raising the Z axis to the initial
       position. This prevents the material from being scratched by the tool.
     - Big thanks to 'seppo' for submitting this idea!

    20220403.1
     - Changed the ACTION_PAUSE_RAISE_Z command to raise the Z axis to machine coordinates Z=334mm instead of the
       previous absolute value of Z=9999mm to keep the preview of the generated g-code realistic and to allow for a
       correct time estimation for the CNC program.
     - In addition, the speed for raising the Z axis was increased from 200mm/min to 3000mm/min and the speed for
       lowering the Z axis after the pause was increased from 200mm/min to 1500mm/min.
     - These 2 values are configurable on the post processor file on the "User configuration" section and are named:
         PAUSE_RAISE_Z_FEED_RATE_UP
         PAUSE_RAISE_Z_FEED_RATE_DOWN
     - Big thanks to 'Ksdmg' for pointing this out!

    20220320.2
     - Changed the onSection() initial positioning to move Z-axis up first, then move X-axis and Y-axis and then Z-axis down

    20220320.1
     - Grouped properties in 3 different categories:
        - Formatting options           (Line numbers, spaces, etc...)
        - Feed rate manipulation       (Custom feed rate, use it?, use G0, etc...)
        - Information to add           (Write machine?, Program?, Post?, Warnings?, Extra info?)

    20220319.1
     - Change feedrate options to a combobox with options:
        - Use feed rate as output by Fusion 360                   (Do nothing)
        - Change feed rate to custom valus when retracted         (Replace fusion 360 feed rate with custom value when retracted)
        - Change G01 to G00 and ignore feed rates when retracted  (Replace fusion 360 G01 moves with G00 moves when retracted)

    20220314.1
     - Added onDwell(seconds) function as example on Autodesk Post Processor Training Guide
     - Added the possibility to setup a manual NC command to pause the job with or without raizing the Z
       axis. The commands are of type Action and the Action text is one of the following:
        - ACTION_PAUSE           -> Pause the spindle and resume after user confirmation
        - ACTION_PAUSE_RAISE_Z   -> Pause the spindle, raise Z, and resume after user confirmation

    20220313.1
     - Added M400 before stopping the spindle to make sure all operations completed successfully
     - Implemented tool rotation to support both CW and CCW tools as defined on Fusion 360. This is currently not
       supported by Snapmaker (at least on A350, but is already implemented for futureproof)
     - Added new option on Fusion 360 to allow user to decide if program information shoud be added
     - Added new option on Fusion 360 to allow user to decide if operation name shoud be added

    20220312.3
     - Changed the post to include an option inside Fusion 360 to allow user to remove or
       not the Fusion 360 rapid move limitation
     - Added a replacement option to replace G1 with G0 when replacing ther retracted feed
       rate
     - Added an option to use additional comments on the file to allow for better
       understanding of the program execution

    20220312.2
     - Added post processor information to the comments on the top of the file

    20220312.1
     - Added a property object with additional information
     - Changed the properties read mode to be compatible with the new property object

    20220310.1
     - Added a property to the post processor to allow users to select the desired
       feed rate for the retracted height. This is changeable on the Fusion 360 post page

    20220302.1
     - Implemented some code to intercept the retract height and overcome the
       Fusion 360 rapid move limit to allow it to travel fast at 6000mm/min
     - Improved the onComment() function to eliminate the Fusion 360 free warning message

    20220301.1
     - Implemented code to read the defined spindle speed and process this speed to be
       compatible with the Fusion 360 defined setting.

    20220207.1
     - Improved the OnClose() code. Tool head does not go to working origin before
       raising the Z axis as it could hit some clamps

    20220117.1
     - First contact ever with a post processor and begining of an investigation journey.
     - Starting to build first functions according to Autodesk Post Processor Training Guide.pdf
*/

// Post processor version in format year month day . version => yyyymmdd.v and author name
{
  POST_VERSION = "v20261207.2";
  AUTHOR_NAME = "Nuno Vaz Oliveira";
  CONTRIBUTOR_NAME = "Caleb McMains"; // [ADDED THIS ONLY SO I COULD DISTINGUISH WHICH POST PROCESS WAS MY EDITS]
}

// User configuration. Please change only these values on this file
{
  MIN_SPINDLE_SPEED = 3000; // Minimum spindle speed. The lower it gets the less torque. 600 is possible but useless...
  MAX_SPINDLE_SPEED = 12000; // Maximum spindle speed. On Snapmaker 2.0 this is 12000rpm
  DWELL_TIME_SPIN_UP = 2; // Dwell time for spin up in seconds. Used immediately after spindle start
  DWELL_TIME_SPIN_DOWN = 3; // Dwell time for spin down in seconds. Used immediately after spindle stop
  PAUSE_RAISE_Z_FEED_RATE_UP = 3000; // Feed rate to raise Z axis on ACTION_PAUSE_RAISE_Z command
  PAUSE_RAISE_Z_FEED_RATE_DOWN = 1500; // Feed rate to return Z axis to position after ACTION_PAUSE_RAISE_Z command
  PAUSE_RAISE_Z_POSITION = 100; // Work Z (mm above work zero) to raise to on ACTION_PAUSE_RAISE_Z. If the tool is already higher, it stays where it is: the pause never moves Z down
  END_OF_PROGRAM_Z_POSITION = 100; // Work Z (mm above work zero) to raise to at the end of the program, to get the tool out of the way
}

// Fusion 360 Kernel Settings
{
  allowedCircularPlanes = 0; // Not supported by Snapmaker 2.0
  allowHelicalMoves = true; // Supported by Snapmaker 2.0
  capabilities = CAPABILITY_MILLING; // All that Snapmaker 2.0 can handle
  certificationLevel = 2; // As recommended on Autodesk Post Processor Training Guide
  description =
    "Snapmaker 2.0 (Marlin) by " +
    AUTHOR_NAME +
    " featuring contributions from " +
    CONTRIBUTOR_NAME; // Shows up on Fusion 360 post window, [CHANGED THIS ONLY SO I COULD DISTINGUISH WHICH POST PROCESS WAS MY EDITS]
  extension = ".cnc"; // As exported by Luban
  setCodePage("ascii"); // As recommended on Autodesk Post Processor Training Guide
  highFeedrate = 6000; // Specifies the high feed mapping mode for rapid moves
  legal =
    "Copyright (C) 2022 " +
    AUTHOR_NAME +
    " featuring contributions from " +
    CONTRIBUTOR_NAME;
  longDescription =
    "Milling post for Snapmaker 2.0" +
    POST_VERSION +
    ", created by " +
    AUTHOR_NAME +
    " featuring contributions from " +
    CONTRIBUTOR_NAME;
  maximumCircularRadius = spatial(1000, MM); // As recommended on Autodesk Post Processor Training Guide
  maximumCircularSweep = toRad(180); // As recommended on Autodesk Post Processor Training Guide
  minimumCircularSweep = toRad(0.01); // As recommended on Autodesk Post Processor Training Guide
  minimumChordLength = spatial(0.01, MM); // As recommended on Autodesk Post Processor Training Guide
  minimumCircularRadius = spatial(0.01, MM); // As recommended on Autodesk Post Processor Training Guide
  minimumRevision = 24000; // As recommended on Autodesk Post Processor Training Guide
  tolerance = spatial(0.002, MM); // As recommended on Autodesk Post Processor Training Guide
  vendor = "Snapmaker"; // Shows up on Fusion 360 post window
  vendorUrl = "http://www.snapmaker.com";
}

// Properties that are changeable on Fusion 360 post process page. New improved version with tooltips and proper writing
properties = {
  writeSnapmakerHeader: {
    title: "Write snapmaker header",
    description:
      "Outputs a complete header as comments that Snapmaker Luban Software reads",
    group: "informationSection",
    type: "boolean",
    value: true,
    scope: "post",
  },
  writeMachiningTimes: {
    title: "Write machining times",
    description:
      "Outputs a estimated amount of time for the whole machining process",
    group: "informationSection",
    type: "boolean",
    value: true,
    scope: "post",
  },
  writeWarnings: {
    title: "Write warnings as comments",
    description:
      "Output comments with warnings for unsupported and ignored functions.",
    group: "informationSection",
    type: "boolean",
    value: true,
    scope: "post",
  },
  writeOperationName: {
    title: "Write operation name",
    description:
      "Output operation name before the operation starts and immediately before spindle turns on.",
    group: "informationSection",
    type: "boolean",
    value: true,
    scope: "post",
  },
  writeProgram: {
    title: "Write program information",
    description:
      "Output additional comments to the file with program name and comments.",
    group: "informationSection",
    type: "boolean",
    value: true,
    scope: "post",
  },
  writeExtraComments: {
    title: "Write extra comments",
    description:
      "Output additional comments to the file to have a better understanding of the post-processor execution steps. Clearing this will produce the cleanest g-code file after the header.",
    group: "informationSection",
    type: "boolean",
    value: true,
    scope: "post",
  },
  writePost: {
    title: "Write post-processor",
    description:
      "Output the post-processor description and version in the header of the code.",
    group: "informationSection",
    type: "boolean",
    order: 0,
    value: true,
    scope: "post",
  },
  retractFeedRate: {
    title: "Custom feed rate when retracted",
    description:
      "Feed rate in mm/min for rapid (G0) moves in every mode, and for G1 moves at or above the retract height in mode 1. Snapmaker runs G0 at the last feed rate used unless one is given, so without this rapids would crawl at the cutting feed. Also written to the header as jog_speed.",
    group: "rapidSection",
    type: "integer",
    range: [1000, 7000],
    value: 2000,
    scope: "post",
  },
  feedRateMode: {
    title: "Rapid feed rate mode",
    description:
      'Select how to handle moves at or above the retract height. 0 -> Don\'t change and use Fusion 360 values. 1 -> Use the "Custom feed rate when retracted" value. 2 -> Replace G1 with G0 (G0 moves use the "Custom feed rate when retracted" value)',
    type: "enum",
    group: "rapidSection",
    values: [
      { title: "0 -> Don't change", id: "0" },
      { title: "1 -> Use custom feed rate", id: "1" },
      { title: "2 -> Replace G1 with G0", id: "2" },
    ],
    value: "1",
    scope: "post",
  },
  writeMachine: {
    title: "Write machine",
    description: "Output the machine settings in the header of the code.",
    group: "informationSection",
    type: "boolean",
    value: true,
    scope: "post",
  },
  showSequenceNumbers: {
    title: "Use sequence numbers",
    description: "Use sequence numbers for each block of outputted code.",
    group: "formattingSection",
    type: "boolean",
    value: false,
    scope: "post",
  },
  sequenceNumberStart: {
    title: "Start sequence number",
    description: "The number at which to start the sequence numbers.",
    group: "formattingSection",
    type: "integer",
    value: 10,
    scope: "post",
  },
  sequenceNumberIncrement: {
    title: "Sequence number increment",
    description:
      "The amount by which the sequence number is incremented by in each block.",
    group: "formattingSection",
    type: "integer",
    value: 1,
    scope: "post",
  },
  separateWordsWithSpace: {
    title: "Separate words with space",
    description: "Adds spaces between words when selected.",
    group: "formattingSection",
    type: "boolean",
    value: true,
    scope: "post",
  },
};

// Properties groups for custom post properties above
groupDefinitions = {
  informationSection: {
    title: "Information Section",
    description:
      "Configure the comments added to the post. Machine, post, program, warnings, etc...",
    collapsed: false,
    order: 0,
  },
  rapidSection: {
    title: "Rapid Feed Rate Section",
    description:
      "Selects what manipulation to add to the feed rate when retracted",
    collapsed: false,
    order: 1,
  },
  formattingSection: {
    title: "Formatting Section",
    description: "Definitions for spacing, line numbers, increments, etc...",
    collapsed: false,
    order: 2,
  },
};

// Formats, Outputs, Modals and Variables
{
  // Linear output and format
  var gFormat = createFormat({ prefix: "G", decimals: 0 }); // Retrieved from examining Luban files
  var mFormat = createFormat({ prefix: "M", decimals: 0 }); // Retrieved from examining Luban files
  var xyzFormat = createFormat({ decimals: unit == MM ? 3 : 4, trim: false }); // As recommended on Autodesk Post Processor Training Guide and including extra option as on Snapmaker original post
  var feedFormat = createFormat({ decimals: unit == MM ? 1 : 2 }); // Retrieved from examining Luban files
  var secFormat = createFormat({ decimals: 3, forceDecimal: true }); // As on Snapmaker original post
  var xOutput = createVariable({ prefix: "X", force: true }, xyzFormat); // As recommended on Autodesk Post Processor Training Guide and from examining Luban files
  var yOutput = createVariable({ prefix: "Y", force: true }, xyzFormat); // As recommended on Autodesk Post Processor Training Guide and from examining Luban files
  var zOutput = createVariable({ prefix: "Z", force: true }, xyzFormat); // As recommended on Autodesk Post Processor Training Guide and from examining Luban files
  var feedOutput = createVariable({ prefix: "F", force: true }, feedFormat); // As recommended on Autodesk Post Processor Training Guide and from examining Luban files
  // Circular output
  var iOutput = createReferenceVariable(
    { prefix: "I", force: true },
    xyzFormat,
  ); // As recommended on Autodesk Post Processor Training Guide and from examining Luban files
  var jOutput = createReferenceVariable(
    { prefix: "J", force: true },
    xyzFormat,
  ); // As recommended on Autodesk Post Processor Training Guide and from examining Luban files
  // Modals
  var gMotionModal = createModal({ force: true }, gFormat); // As recommended on Autodesk Post Processor Training Guide
  var gAbsIncModal = createModal({}, gFormat); // As on Snapmaker original post
  var gUnitModal = createModal({}, gFormat); // As on Snapmaker original post
  // Collected state
  var sequenceNumber; // As recommended on Autodesk Post Processor Training Guide
  var currentWorkOffset; // As recommended on Autodesk Post Processor Training Guide

  var pendingRadiusCompensation = -1; // As recommended on Autodesk Post Processor Training Guide

  // This variable will read the retrack height to manipulate the output from Fusio 360 free in a way that the
  // feed speed will be set to the correct value for moves on the retract plane and above
  var retractHeight = 9999;

  // The Z position of the tool after the last move written. Used by ACTION_PAUSE_RAISE_Z to return to where it was.
  // Undefined until the first move.
  var currentZ;

  // The lowest and highest X, Y and Z of every move written to the file, for the header's min/max values.
  // These are toolpath (tool center) coordinates in the work coordinate system, the same as Luban reports.
  var extents = {
    minX: Infinity,
    maxX: -Infinity,
    minY: Infinity,
    maxY: -Infinity,
    minZ: Infinity,
    maxZ: -Infinity,
  };

  // Holds the Snapmaker header text until onClose, when the line count and toolpath extents are known and can be
  // filled in. Snapmaker uses file_total_lines to show progress and estimate remaining time.
  var snapmakerHeaderText = "";
}

// The writeBlock function writes a block of codes to the output NC file. It will add a sequence number to the block,
// if sequence numbers are enabled and add an optional skip character if this is an optional operation.
// A list of formatted codes and/or text strings are passed to the writeBlock function.
// The code list is separated by commas, so that each code is passed as an individual argument, which allows for the
// codes to be separated by the word separator defined by the setWordSeparator function.
function writeBlock() {
  if (prop_showSequenceNumbers) {
    writeWords2("N" + sequenceNumber, arguments);
    sequenceNumber += prop_sequenceNumberIncrement;
  } else {
    writeWords(arguments);
  }
}

// formatComment is used to format comments. The formatComment function will remove any characters in the comment
// that are not allowed, and add any characters that are mandatory. For Snapmakers, a semi-colon at the beginning.
function formatComment(text) {
  // return ";" + String(text).replace(/[\(\)]/g, ""); // TODO: Need to double check if ( and ) are bad for comments
  return ";" + String(text); // TODO: Need to double check if ( and ) are bad for comments <---I dont think they are cause snapmaker uses them in comments
}

// The writeComment function is defined in the post processor and is used to output comments to the output NC file.
function writeComment(text) {
  writeln(formatComment(text));
}

// The countLines function returns how many lines a block of output text holds, counting every line the way
// Luban does: header, comments and blank lines included. Works with both \n and \r\n line endings.
function countLines(text) {
  if (!text) {
    return 0;
  }
  var newlines = text.split("\n").length - 1;
  // A last line without a newline at the end still counts as a line
  return text.charAt(text.length - 1) == "\n" ? newlines : newlines + 1;
}

// The onComment function is called when the Manual NC command Comment is issued.
// It will format and output the text of the comment to the NC file.
function onComment(message) {
  // Splits comments using ; as separator
  var comments = String(message).split(";");
  // Allow multiple lines of comments per command
  for (comment in comments) {
    // This prevents the warning message from Fusion 360 for Personal Use
    if (
      comments[comment] !=
        "When using Fusion 360 for Personal Use, the feedrate of" &&
      comments[comment] !=
        "rapid moves is reduced to match the feedrate of cutting" &&
      comments[comment] !=
        "moves, which can increase machining time. Unrestricted rapid" &&
      comments[comment] != "moves are available with a Fusion 360 Subscription."
    ) {
      // Write the comment to the file
      writeComment(comments[comment]);
    }
  }
}

// The trackPosition function records a position the tool moves to: it updates currentZ and the toolpath extents
// used in the header. Pass undefined for an axis that does not move.
function trackPosition(x, y, z) {
  if (typeof x == "number") {
    extents.minX = Math.min(extents.minX, x);
    extents.maxX = Math.max(extents.maxX, x);
  }
  if (typeof y == "number") {
    extents.minY = Math.min(extents.minY, y);
    extents.maxY = Math.max(extents.maxY, y);
  }
  if (typeof z == "number") {
    extents.minZ = Math.min(extents.minZ, z);
    extents.maxZ = Math.max(extents.maxZ, z);
    currentZ = z;
  }
}

// The formatExtent function formats one toolpath extent for the header, or 0 if no move ever set it
function formatExtent(value) {
  return isFinite(value) ? xyzFormat.format(value) : "0";
}

// The maxCuttingFeed function returns the highest "Cutting feedrate" setting across all operations, or 0 if no
// operation has one. This is the feed entered in Fusion 360, not lead-in, lead-out, ramp or plunge feeds, which
// matches what Luban writes as work_speed.
function maxCuttingFeed() {
  var maxFeed = 0;
  for (var i = 0; i < getNumberOfSections(); ++i) {
    var section = getSection(i);
    if (section.hasParameter("operation:tool_feedCutting")) {
      maxFeed = Math.max(
        maxFeed,
        section.getParameter("operation:tool_feedCutting"),
      );
    }
  }
  return maxFeed;
}

// The totalMachiningTime function is a custom function to determine the machining time per operation
// and the total machining time for all operations to be done.
// The function outputs and object containing the total time and an array of cycle times for each operation.
// This function can be used anywhere in the file.
function totalMachiningTime() {
  var cycleTime = 0;
  var currentTool;
  var toolChangeTime = 0; // the time in seconds for a tool change
  var sectionCycleTimes = [];

  for (var i = 0; i < getNumberOfSections(); ++i) {
    var section = getSection(i);
    var tool = section.getTool();
    if (currentTool != tool.number) {
      currentTool = tool.number;
      cycleTime += toolChangeTime;
    }
    cycleTime += section.getCycleTime();
    var comment;
    if (section.hasParameter("operation-comment")) {
      comment = section.getParameter("operation-comment");
    }
    sectionCycleTimes.push({
      operation: comment,
      cycleTime: section.getCycleTime(),
    });
  }

  var cycleTimeData = {
    totalCycleTime: cycleTime,
    sectionCycleTimes: sectionCycleTimes,
  };

  return cycleTimeData;
}

// The formatDuration function turns a time in seconds into text like "1h  20min  17sec"
function formatDuration(totalSeconds) {
  var seconds = Math.floor(totalSeconds);
  var hours = Math.floor(seconds / 3600);
  var minutes = Math.floor((seconds % 3600) / 60);
  return hours + "h  " + minutes + "min  " + (seconds % 60) + "sec";
}

// The writeSnapmakerHeader function outputs a header section modeled after a NC file that is made
// from Snapmaker Lubans software.
// This specifically helps when uploading NC files to luban to send it to the machine and the machine
// having access to certain information in the header.
function writeSnapmakerHeader() {
  // Starts snapmaker header
  writeComment(localize("Header Start"));

  // Defines type <-- could be changes to a property where you can select cnc, 3d printing, or laser
  writeComment(localize("header_type: cnc"));

  // Toolhead
  writeComment(localize("tool_head: standardCNCToolheadForSM2"));

  // Writes the machine model if it exists
  machineConfiguration.getModel()
    ? writeComment(localize("machine: ") + machineConfiguration.getModel())
    : writeComment(localize("machine: Snapmaker 2.0 A350"));

  // G-code Flavor
  writeComment(localize("gcode_flavor: marlin"));

  // Placeholder for total lines, filled in by onClose
  writeComment(localize("file_total_lines: LINE_COUNT_PLACEHOLDER"));

  // Writes the estimated time in seconds for the whole process
  writeComment(
    localize(
      "estimated_time(s): " + Math.floor(totalMachiningTime().totalCycleTime),
    ),
  );

  // Writes the toolpath min and max coordinates, used by the machine for its boundary run.
  // These are placeholders filled in by onClose, from the moves actually written to the file.
  writeComment(localize("max_x(mm): MAX_X_PLACEHOLDER"));
  writeComment(localize("max_y(mm): MAX_Y_PLACEHOLDER"));
  writeComment(localize("max_z(mm): MAX_Z_PLACEHOLDER"));
  writeComment(localize("max_b(mm): " + "0"));
  writeComment(localize("min_x(mm): MIN_X_PLACEHOLDER"));
  writeComment(localize("min_y(mm): MIN_Y_PLACEHOLDER"));
  writeComment(localize("min_b(mm): " + "0"));
  writeComment(localize("min_z(mm): MIN_Z_PLACEHOLDER"));

  // Writes the cutting feed rate (the highest "Cutting feedrate" setting across all operations)
  var cuttingFeed = maxCuttingFeed();
  writeComment(
    localize(
      "work_speed(mm/minute): " +
        (cuttingFeed > 0 ? feedFormat.format(cuttingFeed) : "unknown"),
    ),
  );

  // Writes the feed rate used when not carving (G0 rapid moves)
  writeComment(localize("jog_speed(mm/minute): " + prop_retractFeedRate));

  // Hard coded in to match the work size of the Snapmaker A350T
  writeComment(localize("work_size_x: " + "320"));
  writeComment(localize("work_size_y: " + "350"));

  //starts snapmaker header
  writeComment(localize("Header End"));
}

// The onOpen function is called at start of each CAM operation and can be used to define settings used in the
// post processor and output the startup blocks:
//   1. Define settings based on properties
//   2. Define the multi-axis machine configuration
//   3. Output program name and header
//   4. Perform checks for duplicate tool numbers and work offsets
//   5. Output initial startup codes
function onOpen() {
  // Read properties from post to internal variables
  prop_writeSnapmakerHeader = getProperty("writeSnapmakerHeader");
  prop_writeMachiningTimes = getProperty("writeMachiningTimes");
  prop_writeWarnings = getProperty("writeWarnings");
  prop_writeOperationName = getProperty("writeOperationName");
  prop_writeProgram = getProperty("writeProgram");
  prop_writeExtraComments = getProperty("writeExtraComments");
  prop_writePost = getProperty("writePost");
  prop_feedRateMode = getProperty("feedRateMode");
  prop_retractFeedRate = getProperty("retractFeedRate");
  prop_writeMachine = getProperty("writeMachine");
  prop_showSequenceNumbers = getProperty("showSequenceNumbers");
  prop_sequenceNumberStart = getProperty("sequenceNumberStart");
  prop_sequenceNumberIncrement = getProperty("sequenceNumberIncrement");
  prop_separateWordsWithSpace = getProperty("separateWordsWithSpace");
  // Expand prop_feedRateMode to other variables (this makes the code compatible with previous version where "prop_feedRateMode" wasn't implemented yet
  prop_useRetractFeedRate = prop_feedRateMode == 1 ? true : false;
  prop_useG0notG1 = prop_feedRateMode == 2 ? true : false;

  // Process property separateWordsWithSpace
  if (!prop_separateWordsWithSpace) {
    setWordSeparator("");
  }

  // Read property sequenceNumberStart
  sequenceNumber = prop_sequenceNumberStart;

  // Capture the snapmaker header instead of writing it now. Its file_total_lines value is filled in by
  // onClose once the whole file has been generated and the lines can be counted.
  if (prop_writeSnapmakerHeader) {
    redirectToBuffer();
    writeSnapmakerHeader();
    writeln("");
    snapmakerHeaderText = getRedirectionBuffer();
    closeRedirection();
  }

  // Everything after the header goes to a buffer. onClose counts its lines and writes it to the file.
  redirectToBuffer();

  // Write program info
  if (prop_writeProgram) {
    writeComment(localize("Program"));
    if (programName) {
      writeComment(localize(" -> Name") + "        : " + programName);
    }
    if (programComment) {
      writeComment(localize(" -> Comment") + "     : " + programComment);
    }
  }

  // Get machine info
  var description = "Snapmaker 2.0 (Marlin)";
  var vendor = "Snapmaker";
  var vendorUrl = "http://www.snapmaker.com";
  var model = machineConfiguration.getModel();

  // Write machine info
  if (prop_writeMachine && (vendor || model || description)) {
    writeComment(localize("Machine"));
    if (vendor) {
      writeComment(localize(" -> Vendor") + "      : " + vendor);
    }
    if (vendorUrl) {
      writeComment(localize(" -> Vendor URL") + "  : " + vendorUrl);
    }
    if (model) {
      writeComment(localize(" -> Model") + "       : " + model);
    }
    if (description) {
      writeComment(localize(" -> Description") + " : " + description);
    }
  }

  // Write post info
  if (prop_writePost) {
    writeComment(localize("Post-Processor"));
    writeComment(localize(" -> Author") + "      : " + AUTHOR_NAME);
    writeComment(localize(" -> Contributor") + " : " + CONTRIBUTOR_NAME);
    writeComment(localize(" -> Version") + "     : " + POST_VERSION);
    writeComment(localize(" -> Description") + " : " + longDescription);
  }

  // Writes Estimated Times
  if (prop_writeMachiningTimes) {
    var machiningTime = totalMachiningTime();
    writeComment(localize("Estimated Machining Time"));
    for (var i = 0; i < machiningTime.sectionCycleTimes.length; i++) {
      writeComment(
        " -> " +
          formatDuration(machiningTime.sectionCycleTimes[i].cycleTime) +
          "     : Operation " +
          machiningTime.sectionCycleTimes[i].operation,
      );
    }
    writeComment(
      " -> " + formatDuration(machiningTime.totalCycleTime) + "     : Total",
    );
    writeln("");
  }

  // Check unit and process it as on Snapmaker original post
  switch (unit) {
    case IN:
      error(
        localize(
          "Please select millimeters as unit when post processing. Inch mode is not supported.",
        ),
      );
      return;
    case MM:
      // Define working unit as millimeters
      if (prop_writeExtraComments)
        writeComment(localize("Set units to millimeters"));
      writeBlock(gUnitModal.format(21));
      break;
  }

  // Set absolute coordinates
  if (prop_writeExtraComments)
    writeComment(localize("Set working units as absolute positioning system"));
  writeBlock(gAbsIncModal.format(90));

  // Adds a space between top section and tool paths
  if (prop_writeExtraComments) writeln("");

  // Forces the output of the linear axes (X, Y, Z) on the next motion block
  forceXYZ();
}

// The onSection function is called at start of each CAM operation and controls the output of the following blocks:
//   1. End of previous section
//   2. Operation comments and notes
//   3. Tool change
//   4. Work plane
//   5. Initial position
function onSection() {
  // Start of an operation

  // Separates this line from the read parameters from the onParameter() function
  if (prop_writeExtraComments) writeln("");

  // Writes the comment for the current operation
  if (prop_writeOperationName) {
    if (hasParameter("operation-comment")) {
      var comment = getParameter("operation-comment");
      if (comment) {
        writeComment(localize("Operation name: " + comment));
      }
    }
    if (hasParameter("operation:tool_description")) {
      writeComment(
        localize("Tool name: ") + getParameter("operation:tool_description"),
      );
    }
  }

  // tool change not supported

  // Forces the output of the linear axes (X, Y, Z) on the next motion block
  forceXYZ();

  // pure 3D - This piece of code is from the Autodesk Post Processor Training Guide. Left here as it's also present on Snapmaker original post. Needed? Not sure...
  var remaining = currentSection.workPlane;
  if (!isSameDirection(remaining.forward, new Vector(0, 0, 1))) {
    error(localize("Tool orientation is not supported."));
    return;
  }
  setRotation(remaining);

  // coolant not supported

  // Forces output on all axes and feedrate on the next motion block
  forceAny();

  // Gets the initial position of the tool path that is about to start
  var initialPosition = getFramePosition(currentSection.getInitialPosition());

  // On the first tool path (section), or if the tool is below the starting height, raise the Z-axis to the Z value
  // of the starting tool path first, to prevent tool collision when going to the next starting point diagonally
  if (isFirstSection() || getCurrentPosition().z < initialPosition.z) {
    if (prop_writeExtraComments)
      writeComment(localize("Raise Z axis to safe position"));
    writeBlock(
      gMotionModal.format(0),
      zOutput.format(initialPosition.z),
      feedOutput.format(prop_retractFeedRate),
    );
    trackPosition(undefined, undefined, initialPosition.z);
  }

  // Forces the output of gMotionModal on the next call (Kept from Snapmaker original post)
  gMotionModal.reset();

  // Converts the spindle RPM to a correct value between MIN_SPINDLE_SPEED and MAX_SPINDLE_SPEED
  // and converts it to a percentage
  var tSpeed = tool.spindleRPM;
  if (tSpeed < MIN_SPINDLE_SPEED) {
    tSpeed = MIN_SPINDLE_SPEED;
  }
  if (tSpeed > MAX_SPINDLE_SPEED) {
    tSpeed = MAX_SPINDLE_SPEED;
  }
  var tSpeedPercent = (tSpeed * 100) / MAX_SPINDLE_SPEED;
  if (prop_writeExtraComments)
    writeComment(
      "Set tool speed to " +
        tSpeed +
        "RPM" +
        (tSpeed != tool.spindleRPM
          ? " (tool asks for " + tool.spindleRPM + "RPM, outside machine range)"
          : "") +
        ", or " +
        Math.ceil(tSpeedPercent) +
        "% in " +
        (toolClockWise == 1 ? "CW" : "CCW") +
        " direction",
    );
  writeBlock(
    mFormat.format(4 - toolClockWise) + " P" + Math.ceil(tSpeedPercent),
  );
  // Dwell to allow the spindle to spin up
  if (prop_writeExtraComments)
    writeComment(
      localize(
        "Dwell for " +
          DWELL_TIME_SPIN_UP +
          " seconds to allow the spindle to spin up",
      ),
    );
  writeBlock("G4 S" + DWELL_TIME_SPIN_UP);

  // Move to starting position
  writeBlock(
    gAbsIncModal.format(90),
    gMotionModal.format(0),
    xOutput.format(initialPosition.x),
    yOutput.format(initialPosition.y),
    zOutput.format(initialPosition.z),
    feedOutput.format(prop_retractFeedRate),
  );
  trackPosition(initialPosition.x, initialPosition.y, initialPosition.z);
}

// The onSectionEnd function can be used to define the end of an operation, but in most post processors this is handled
// in the onSection function. The reason for this is that different output will be generated depending on if there is a
// tool change, WCS change, or Work Plane change and this logic is handled in the onSection function (see the
// insertToolCall variable), though it could be handled in the onSectionEnd function if desired by referencing the
// getNextSection and isLastSection functions.
function onSectionEnd() {
  // Separates this section from next section or from bottom section
  if (prop_writeExtraComments) writeln("");

  // Forces all axes and the feedrate on the next motion block
  forceAny();
}

// The force functions are used to force the output of the specified axes and/or feedrate the next time they are
// supposed to be output, even if it has the same value as the previous value.
// Forces the output of the linear axes (X, Y, Z) on the next motion block.
function forceXYZ() {
  // Forces the output of the linear axe X on the next motion block
  xOutput.reset();
  // Forces the output of the linear axe Y on the next motion block
  yOutput.reset();
  // Forces the output of the linear axe Z on the next motion block
  zOutput.reset();
}

// The force functions are used to force the output of the specified axes and/or feedrate the next time they are
// supposed to be output, even if it has the same value as the previous value.
// Forces all axes and the feedrate on the next motion block
function forceAny() {
  // Forces the output of the linear axes (X, Y, Z) on the next motion block
  forceXYZ();
  // Forces the output of the feedrate on the next motion block
  feedOutput.reset();
}

// The onDwell function can be called by a Manual NC command, directly from HSM, or from the post processor.
// The Manual NC command that calls onDwell is described in the Manual NC Commands chapter. Internal calls to
// onDwell are usually generated when expanding a cycle. The post processor itself will call onDwell directly to
// output a dwell block.
function onDwell(seconds) {
  // Check if secconds is excessive and output a warning
  if (seconds > 99999.999) {
    warning(localize("Dwelling time is out of range."));
  }
  // Clamp secconds between 0.001 and 99999.999 (1 millisecond to 1 day 3 hours 46 minutes and 39.999 seconds)
  seconds = clamp(0.001, seconds, 99999.999);
  // Output informative comment
  if (prop_writeExtraComments)
    writeComment(
      "Manual command OnDwell was requested for " + seconds + " second(s)",
    );
  // Execute dwell
  writeBlock(gFormat.format(4), "S" + secFormat.format(seconds));
}

// The onSpindleSpeed function is used to output changes in the spindle speed during an operation, typically
// from the post processor engine when expanding a cycle.
// This is not supported by the Snapmaker Original and 2.0 and it's only implemented to prevent bad Gcode output.
function onSpindleSpeed(spindleSpeed) {
  // Spindle speed change during operation is not supported
  if (prop_writeWarnings)
    writeComment(
      "WARNING: Unsupported onSpindleSpeed(spindleSpeed) during toolpath was invoked and ignored",
    );
}

// Almost all parameters used for creating a machining operation in HSM are passed to the post processor.
// Common parameters are available using built in post processor variables (currentSection, tool, cycle, etc.) as
// well as being made available as parameters. Other parameters are passed to the onParameter function.
// This will capture parameters sent to the post-processor and execute needed actions
function onParameter(param_name, param_value) {
  // Read parameter "operation:retractHeight_value"
  // This will be used to increase the feed rate on planes at retracted height or above
  if (param_name == "operation:retractHeight_value") {
    retractHeight = param_value;
    if (prop_writeExtraComments)
      writeComment(
        'Parameter "operation:retractHeight_value" read successfully with a value of ' +
          retractHeight,
      );
  }

  // Read parameter "operation:tool_clockwise"
  // This will be used to have the tool rotating in the correct direction. CW or CCW
  if (param_name == "operation:tool_clockwise") {
    toolClockWise = param_value;
    if (prop_writeExtraComments)
      writeComment(
        'Parameter "operation:tool_clockwise" read successfully with a value of ' +
          (toolClockWise == 1 ? "CW" : "CCW"),
      );
  }

  // Read parameter "action"
  // This will be used to have special command executed manually
  if (param_name == "action") {
    // Checks what parameter was passed
    switch (param_value) {
      case "ACTION_PAUSE": // User passed command to pause the job. M76
        if (prop_writeExtraComments)
          writeComment('Manual NC command action "ACTION_PAUSE" invoked');
        if (prop_writeExtraComments) writeComment("Executing job pause");
        // Write block with Pause command
        writeBlock(mFormat.format(76));
        if (prop_writeExtraComments) writeln("");
        break;
      case "ACTION_PAUSE_RAISE_Z": // User passed command to pause the job and raise Z. Raise, M76, Un-Raise
        if (prop_writeExtraComments)
          writeComment(
            'Manual NC command action "ACTION_PAUSE_RAISE_Z" invoked',
          );
        // Raises Z axis straight up to work Z = PAUSE_RAISE_Z_POSITION. This is in work coordinates (no G53), so the
        // height is the same no matter how the machine is set up. If the tool is already higher, it stays where it
        // is, so this never moves Z down.
        var pauseZ =
          currentZ === undefined
            ? PAUSE_RAISE_Z_POSITION
            : Math.max(currentZ, PAUSE_RAISE_Z_POSITION);
        if (prop_writeExtraComments) writeComment("Raising Z");
        writeBlock(
          gMotionModal.format(1),
          zOutput.format(pauseZ),
          feedOutput.format(PAUSE_RAISE_Z_FEED_RATE_UP),
        );
        if (prop_writeExtraComments) writeComment("Executing job pause");
        // Write block with Pause command
        writeBlock(mFormat.format(76));
        // Lowers Z axis back to where it was before the pause
        if (currentZ !== undefined) {
          if (prop_writeExtraComments)
            writeComment("Reverting Z to previous location");
          writeBlock(
            gMotionModal.format(1),
            zOutput.format(currentZ),
            feedOutput.format(PAUSE_RAISE_Z_FEED_RATE_DOWN),
          );
        }
        // Counts the raised height in the header's max_z, without changing currentZ (the tool returned)
        extents.maxZ = Math.max(extents.maxZ, pauseZ);
        if (prop_writeExtraComments) writeln("");
        break;
      default:
        if (prop_writeWarnings)
          writeComment(
            'WARNING: Unknown action parameter "' +
              param_value +
              '" was invoked and ignored',
          );
        if (prop_writeWarnings) writeln("");
    }
  }
}

// The onRadiusCompensation function is called when the radius (cutter) compensation mode changes.
// It will typically set the pending compensation mode, which will be handled in the motion functions (onRapid,
// onLinear, onCircular, etc.). Radius compensation, when enabled in an operation, will be enabled on the move
// approaching the part and disabled after moving off the part.
function onRadiusCompensation() {
  // As recommended on Autodesk Post Processor Training Guide
  pendingRadiusCompensation = radiusCompensation;
}

// The onRapid function handles rapid positioning moves (G00) while in 3-axis mode. The tool position is passed
// as the _x, _y, _z arguments. The format of the onRapid function is pretty basic, it will handle a change in
// radius compensation, may determine if the rapid moves should be output at a high feedrate (due to the machine
// making dogleg moves while in rapid mode), and output the rapid move to the NC file.
function onRapid(_x, _y, _z) {
  // Format tool position for output
  var x = xOutput.format(_x);
  var y = yOutput.format(_y);
  var z = zOutput.format(_z);

  // Ignore if tool does not move
  if (x || y || z) {
    // Handle radius compensation
    if (pendingRadiusCompensation >= 0) {
      error(
        localize(
          "Radius compensation mode cannot be changed at rapid traversal.",
        ),
      );
      return;
    }
    // Output move in rapid mode. The feed rate is given because Snapmaker runs G0 at the last feed rate used
    writeBlock(
      gMotionModal.format(0),
      x,
      y,
      z,
      feedOutput.format(prop_retractFeedRate),
    );
    trackPosition(_x, _y, _z);
    // Forces the output of the feedrate on the next motion block
    feedOutput.reset();
  }
}

// The onLinear function handles linear moves (G01) at a feedrate while in 3-axis mode. The tool position is passed
// as the _x, _y, _z arguments. The format of the onLinear function is pretty basic, it will handle a change in
// radius compensation and outputs the linear move to the NC file.
function onLinear(_x, _y, _z, feed) {
  // Checks for retrack to overcome Fusion 360 limitation
  var isRetractedHeight = false;
  if (_z >= retractHeight) {
    isRetractedHeight = true;
  }

  // Force move when radius compensation changes
  if (pendingRadiusCompensation >= 0) {
    // Forces the output of the linear axe X on the next motion block
    xOutput.reset();
    // Forces the output of the linear axe Y on the next motion block
    yOutput.reset();
  }
  // Format tool position for output
  var x = xOutput.format(_x);
  var y = yOutput.format(_y);
  var z = zOutput.format(_z);
  var f = feedOutput.format(feed);

  // This will set the feed value to the specified above "retrctFeedRate"
  // on planes equal or above the retrached height in Z axis
  if (isRetractedHeight && !prop_useG0notG1) {
    if (prop_useRetractFeedRate) {
      f = feedOutput.format(prop_retractFeedRate);
    }
  }

  // Ignore if tool does not move
  if (x || y || z) {
    // Handle radius compensation changes
    if (pendingRadiusCompensation >= 0) {
      error(localize("Radius compensation mode is not supported."));
      return;
      // Output non-compensation change move at feedrate
    } else {
      if (isRetractedHeight && prop_useG0notG1) {
        // Ignore feed rate as we are on retracted height and use G0 at the custom feed rate
        if (prop_writeExtraComments)
          writeComment(
            "Ignoring feed rate " + f + " and using G0 instead of G1",
          );
        // output next block
        writeBlock(
          gMotionModal.format(0),
          x,
          y,
          z,
          feedOutput.format(prop_retractFeedRate),
        );
        // Forces the output of the feedrate on the next motion block
        feedOutput.reset();
      } else {
        if (isRetractedHeight && prop_useRetractFeedRate) {
          // Ignore feed rate as we are on retracted height and use user defined feed rate
          if (prop_writeExtraComments)
            writeComment(
              "Ignoring Fusion 360 feed rate and using defined feed rate of " +
                f,
            );
        }
        // Normal case. Use feed rate specified and output next block
        writeBlock(gMotionModal.format(1), x, y, z, f);
      }
      trackPosition(_x, _y, _z);
    }
  } else if (f) {
    if (getNextRecord().isMotion()) {
      // Try not to output feed without motion
      // Forces the output of the feedrate on the next motion block
      feedOutput.reset();
    } else {
      // output next block
      writeBlock(gMotionModal.format(1), f);
    }
  }
}

// The onRapid5D function handles rapid positioning moves (G00) in multi-axis operations. The tool position is
// passed as the _x, _y, _z arguments and the rotary angles as the _a, _b, _c arguments. If a machine configuration
// has not been defined, then _a, _b, _c contains the tool axis vector. The onRapid5D function will be called for all
// rapid moves in a multi-axis operation, even if the move is only a 3-axis linear move without rotary movement.
// This is not supported by the Snapmaker Original and 2.0 and it's only implemented to prevent bad Gcode output.
function onRapid5D(_x, _y, _z, _a, _b, _c) {
  // Rapid positioning moves (G00) in multi-axis operations is not supported
  error(localize("Multi-axis motion is not supported."));
  if (prop_writeWarnings)
    writeComment(
      'WARNING: Unsupported "onRapid5D(_x, _y, _z, _a, _b, _c)" was invoked and ignored',
    );
}

// The onLinear5D function handles cutting moves (G01) in multi-axis operations. The tool position is passed as the
// _x, _y, _z arguments and the rotary angles as the _a, _b, _c arguments. If a machine configuration has not been
// defined, then _a, _b, _c contains the tool axis vector. The onLinear5D function will be called for all cutting
// moves in a multi-axis operation, even if the move is only a 3-axis linear move without rotary movement.
// This is not supported by the Snapmaker Original and 2.0 and it's only implemented to prevent bad Gcode output.
function onLinear5D(_x, _y, _z, _a, _b, _c, feed) {
  // Cutting moves (G01) in multi-axis operations is not supported
  error(localize("Multi-axis motion is not supported."));
  if (prop_writeWarnings)
    writeComment(
      'WARNING: Unsupported "onLinear5D(_x, _y, _z, _a, _b, _c, feed)" was invoked and ignored',
    );
}

// The onCircular function is called whenever there is circular, helical, or spiral motion. The circular move can be
// in any of the 3 standard planes, XY-plane, YZ-plane, or ZX-plane, it is up to the onCircular function to determine
// which types of circular are valid for the machine and to correctly format the output.
function onCircular(clockwise, cx, cy, cz, x, y, z, feed) {
  // Disallow radius compensation
  if (pendingRadiusCompensation >= 0) {
    error(
      localize(
        "Radius compensation cannot be activated/deactivated for a circular move.",
      ),
    );
    return;
  }

  /***
        From this point down, the remaining of this function is identical to Snapmaker original
        post with the exception of the trackPosition calls.
        Note: allowedCircularPlanes = 0, so Fusion 360 turns arcs into straight lines and this function is not
        called. It is kept for completeness.
    ***/

  var start = getCurrentPosition();

  if (isFullCircle()) {
    // Full 360 degree circles
    if (isHelical()) {
      linearize(tolerance);
      return;
    }

    switch (getCircularPlane()) {
      case PLANE_XY:
        // output next block
        writeBlock(
          gMotionModal.format(clockwise ? 2 : 3),
          xOutput.format(x),
          iOutput.format(cx - start.x, 0),
          jOutput.format(cy - start.y, 0),
          feedOutput.format(feed),
        );
        trackPosition(x, y, z);
        break;
      default:
        linearize(tolerance);
    }
  } else {
    switch (getCircularPlane()) {
      case PLANE_XY:
        trackPosition(x, y, z);
        // output next block
        writeBlock(
          gMotionModal.format(clockwise ? 2 : 3),
          xOutput.format(x),
          yOutput.format(y),
          zOutput.format(z),
          iOutput.format(cx - start.x, 0),
          jOutput.format(cy - start.y, 0),
          feedOutput.format(feed),
        );
        break;
      default:
        linearize(tolerance);
    }
  }
}

// Define commands supported by Snapmakers
var mapSnapmakerCommand = {
  COMMAND_STOP: 0,
  COMMAND_END: 2,
  COMMAND_SPINDLE_CLOCKWISE: 3,
  COMMAND_SPINDLE_COUNTERCLOCKWISE: 4,
  COMMAND_STOP_SPINDLE: 5,
};

// The onCommand function can be called by a Manual NC command, directly from HSM, or from the post processor.
function onCommand(command) {
  // Ignore all unsupported commands and process the supported ones
  switch (command) {
    case COMMAND_ACTIVATE_SPEED_FEED_SYNCHRONIZATION:
      return;
    case COMMAND_ALARM:
      return;
    case COMMAND_ALERT:
      return;
    case COMMAND_BREAK_CONTROL:
      return;
    case COMMAND_CALIBRATE:
      return;
    case COMMAND_CHANGE_PALLET:
      return;
    case COMMAND_CLEAN:
      return;
    case COMMAND_CLOSE_DOOR:
      return;
    case COMMAND_COOLANT_OFF:
      return;
    case COMMAND_COOLANT_ON:
      return;
    case COMMAND_DEACTIVATE_SPEED_FEED_SYNCHRONIZATION:
      return;
    case COMMAND_EXACT_STOP:
      return;
    case COMMAND_LOAD_TOOL:
      return;
    case COMMAND_LOCK_MULTI_AXIS:
      return;
    case COMMAND_MAIN_CHUCK_CLOSE:
      return;
    case COMMAND_MAIN_CHUCK_OPEN:
      return;
    case COMMAND_OPEN_DOOR:
      return;
    case COMMAND_OPTIONAL_STOP:
      return;
    case COMMAND_ORIENTATE_SPINDLE:
      return;
    case COMMAND_POWER_OFF:
      return;
    case COMMAND_POWER_ON:
      return;
    case COMMAND_SECONDARY_CHUCK_CLOSE:
      return;
    case COMMAND_SECONDARY_CHUCK_OPEN:
      return;
    case COMMAND_SECONDARY_SPINDLE_SYNCHRONIZATION_ACTIVATE:
      return;
    case COMMAND_SECONDARY_SPINDLE_SYNCHRONIZATION_DEACTIVATE:
      return;
    case COMMAND_START_CHIP_TRANSPORT:
      return;
    case COMMAND_START_SPINDLE:
      onCommand(
        tool.clockwise
          ? COMMAND_SPINDLE_CLOCKWISE
          : COMMAND_SPINDLE_COUNTERCLOCKWISE,
      );
      return;
    case COMMAND_STOP_CHIP_TRANSPORT:
      return;
    case COMMAND_TOOL_MEASURE:
      return;
    case COMMAND_UNLOCK_MULTI_AXIS:
      return;
    case COMMAND_VERIFY:
      return;
  }

  // Handle commands that output a single M-code and were not ignored on the switch statement above
  var stringId = getCommandStringId(command);
  var mcode = mapSnapmakerCommand[stringId];
  if (mcode != undefined) {
    // Output next block
    writeBlock(mFormat.format(mcode));
  } else {
    onUnsupportedCommand(command);
  }
}

// The onClose function is called at the end of the last operation, after onSectionEnd. It is used to define the end
// of an operation, if not handled in onSectionEnd, and to output the end-of-program codes.
function onClose() {
  // Wait for moves to complete
  if (prop_writeExtraComments)
    writeComment("Wait for moves to finish before running next instruction");
  // Output next block
  writeBlock(mFormat.format(400));
  // Stop spindle
  if (prop_writeExtraComments) writeComment("Stopping spindle");
  // Output next block
  writeBlock(mFormat.format(5));
  // Dwell to allow the spindle to spin down
  if (prop_writeExtraComments)
    writeComment(
      localize(
        "Dwell for " +
          DWELL_TIME_SPIN_DOWN +
          " seconds to allow the spindle to spin down",
      ),
    );
  // output next block
  writeBlock("G4 S" + DWELL_TIME_SPIN_DOWN);

  // Raise Z to get the tool out of the way. This is in work coordinates; if it is past the top of the machine's
  // travel, the firmware's soft endstops stop it at the top.
  if (prop_writeExtraComments)
    writeComment(
      localize(
        "Move Z axis to " +
          END_OF_PROGRAM_Z_POSITION +
          "mm above work zero to get it out of the way",
      ),
    );
  writeBlock(
    gFormat.format(0),
    zOutput.format(END_OF_PROGRAM_Z_POSITION),
    feedOutput.format(prop_retractFeedRate),
  );
  trackPosition(undefined, undefined, END_OF_PROGRAM_Z_POSITION);

  // Stop buffering and take the program text that was generated since onOpen
  var programText = getRedirectionBuffer();
  closeRedirection();

  // Fill in the header values that are only known now, then write the header followed by the program
  if (prop_writeSnapmakerHeader) {
    var totalLines = countLines(snapmakerHeaderText) + countLines(programText);
    var header = snapmakerHeaderText
      .replace("LINE_COUNT_PLACEHOLDER", totalLines)
      .replace("MAX_X_PLACEHOLDER", formatExtent(extents.maxX))
      .replace("MAX_Y_PLACEHOLDER", formatExtent(extents.maxY))
      .replace("MAX_Z_PLACEHOLDER", formatExtent(extents.maxZ))
      .replace("MIN_X_PLACEHOLDER", formatExtent(extents.minX))
      .replace("MIN_Y_PLACEHOLDER", formatExtent(extents.minY))
      .replace("MIN_Z_PLACEHOLDER", formatExtent(extents.minZ));
    write(header);
  }
  write(programText);
}
