# **The OpenFreddy Project**

# About

**OpenFreddy** is an open-source recreation of Scott Cawthon’s “Five Nights at Freddy’s” in the Godot engine. It attempts to keep gameplay and atmosphere as true to the original game as is possible, while adding customization options and reimplementing Clickteam-exclusive features using the equivalent features in Godot.

**OpenFreddy** is **free and open-source software** under GNU GPL v3.0. This does not extend to Five Nights at Freddy’s, its assets, its characters, or its original game code. Under no circumstances will the sharing of copyrighted media be tolerated in any OpenFreddy community spaces. Discussion involving the acquisition of the assets of Five Nights at Freddy’s without having a legally obtained copy from a legitimate distributor will be met with a ban, no exceptions.

# Discord

Join our community for announcements and discussion about OpenFreddy\!  
[https\://discord.gg/7sHCBSTZX9](https://discord.gg/7sHCBSTZX9)

# Features

* Fully playable all the way through Night 7  
* Game speed no longer tied to framerate  
* In-game settings:  
  * Volume  
  * FPS limit  
  * VSync  
  * Fullscreen  
  * Controller hints  
  * Texture filtering  
* Improved UI  
  * Godot Control-based UI used whenever applicable, simplifying UI extension and customization  
  * Fixed-resolution UI text sprites replaced with scalable labels  
* Improved controls  
  * Office camera speed linearly increases based on distance to edge of window  
  * Buttons register a double-click as two separate clicks  
  * Full gamepad support with Xbox and Playstation glyphs

# Starter Guide

NOTE: Linux (Ubuntu/Debian) support is currently being worked on. In order to play OpenFreddy on a Linux system, follow the instructions below either from a Windows partition or virtual machine, then open the completed Godot project from your Linux installation. Thank you for your patience\!

## Prerequisites

1. Download and install Five Nights at Freddy’s from a legitimate game distribution service.  
2. Download .NET Desktop Runtime 6.0 from [https\://dotnet.microsoft.com/en-us/download/dotnet/6.0](https://dotnet.microsoft.com/en-us/download/dotnet/6.0) (Right-hand column, second header). Complete the installation process. .NET 6.0 is required to run CTFAK.  
3. Go to [https\://github.com/Mrr7782/CTFAK2.0-compiled/releases/tag/Release](https://github.com/Mrr7782/CTFAK2.0-compiled/releases/tag/Release) and download CTFAK.Cli.zip.  
4. Go to [https\://github.com/PunkRockIzzy/OpenFreddy-Asset-Tool](https://github.com/PunkRockIzzy/OpenFreddy-Asset-Tool) and download the latest OpenFreddy Asset Tool release version.  
5. Go to [https\://godotengine.org/download](https://godotengine.org/download) and download stable version 4.8.  
6. Download this repository as a zip file, or clone it to your preferred project folder.  
7. Unzip downloaded archives to a convenient location.

## Dumping Assets

1. Run “CTFAK.Cli.exe” from the folder you unzipped the archive to.  
2. When prompted for the game path, provide the path to your installed Five Nights at Freddy’s executable (e.g. “C:\\Program Files (x86)\\Steam\\steamapps\\common\\Five Nights at Freddy’s\\FiveNightsatFreddys.exe”). You can drag-and-drop the program file onto the terminal window. Hit enter.  
3. When prompted for parameters, simply hit enter.  
4. You will be presented with a list of dumping tools. Type “4” and hit enter to run the Sound Dumper.  
5. When the Sound Dumper has finished, type “6” and hit enter to run the Sorted Image Dumper.  
6. When the Sorted Image Dumper has finished, type “0” and hit enter to exit the program.  
7. There will be a new folder called “Dumps” in the program directory, which contains the dumped assets. Navigate to the “Five Nights at Freddys” folder and move the “Sorted Images” and “Sounds” folders to the OpenFreddy Asset Tool program folder.

## Sorting Assets

1. Run “OpenFreddyAssetTool.exe” from the folder you unzipped the archive to.  
2. When prompted for the Sorted Images path, type “./Sorted Images” and hit enter.  
3. When prompted for the Sounds path, type “./Sounds” and hit enter.  
4. The program will run for a bit and create a new folder called “output” in the program directory. This contains the organized asset files that the OpenFreddy Godot project needs to function. Copy the “Art” and “Sound” folders to the OpenFreddy project folder.

## Using Godot

1. Run “Godot\_v4.8-stable\_win64.exe” from the folder you unzipped the archive to.  
2. Press the “Import” button located at the top-left corner of the window.  
3. In the file browser window, navigate to the folder containing OpenFreddy’s project folder. Select (highlight) the project folder and press the “Select This Folder” button located at the bottom-center of the window.  
4. The OpenFreddy project will now appear in the project list. Double-click it to open the project.  
5. Wait for the resource importation process to complete.

## Generating Program

1. From the “Project” dropdown menu located at the top of the screen, press the “Export…” button.  
2. If prompted to install export presets, follow the instructions to install the right preset for your system.  
3. Once installed, press the “Export Project…” button located at the bottom of the “Export” window.  
4. Save the program to a convenient location.  
5. Once the exportation process completes, you’re done\! The OpenFreddy executable is located in the path you specified and is ready to play.

# Contact

If you need to reach me to discuss OpenFreddy, please send an email to [izzypunkrock@gmail.com](mailto:izzypunkrock@gmail.com).
