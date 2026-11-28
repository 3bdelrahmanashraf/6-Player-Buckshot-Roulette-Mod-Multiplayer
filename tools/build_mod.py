#!/usr/bin/env python3
"""
Build mod.pck for 5-6 Player Mod
"""

import os
import sys
import subprocess
import shutil
import argparse

def build_mod(player_count, godot_path, mod_dir, output_dir):
    """Build mod.pck for specified player count"""
    print(f"Building mod for {player_count} players...")

    # Determine source directory
    if player_count == 5:
        src_dir = os.path.join(mod_dir, 'scenes', '5_players')
        script_dir = os.path.join(mod_dir, 'scripts')
    elif player_count == 6:
        src_dir = os.path.join(mod_dir, 'scenes', '6_players')
        script_dir = os.path.join(mod_dir, 'scripts')
    else:
        print(f"ERROR: Invalid player count {player_count}")
        return False

    # Create temporary build directory
    build_dir = os.path.join(output_dir, f'build_{player_count}p')
    if os.path.exists(build_dir):
        shutil.rmtree(build_dir)
    os.makedirs(build_dir)

    # Copy modified scenes
    scenes_dst = os.path.join(build_dir, 'scenes')
    os.makedirs(scenes_dst)
    for item in os.listdir(src_dir):
        s = os.path.join(src_dir, item)
        d = os.path.join(scenes_dst, item)
        if os.path.isdir(s):
            shutil.copytree(s, d)
        else:
            shutil.copy2(s, d)

    # Copy modified scripts
    scripts_dst = os.path.join(build_dir, 'scripts')
    os.makedirs(scripts_dst)
    for item in os.listdir(script_dir):
        if item.endswith(f'_{player_count}p.gd') or item == 'mod_main.gd':
            s = os.path.join(script_dir, item)
            d = os.path.join(scripts_dst, item.replace(f'_{player_count}p', ''))
            shutil.copy2(s, d)

    # Copy models
    models_src = os.path.join(mod_dir, 'resources', 'models')
    models_dst = os.path.join(build_dir, 'models')
    if os.path.exists(models_src):
        shutil.copytree(models_src, models_dst)

    # Create Godot export preset file
    export_preset = f"""[preset.mod_{player_count}p]
name="PCK Mod {player_count} Players"
export_filter="res://mod/**"
include_filter="res://mod/**"
export_path="mod_{player_count}p.pck"
"""
    preset_file = os.path.join(build_dir, 'export_presets.cfg')
    with open(preset_file, 'w') as f:
        f.write(export_preset)

    # Create project.godot for build
    project_file = os.path.join(build_dir, 'project.godot')
    project_content = f"""[application]
config/name="Buckshot Roulette Mod {player_count}P"
config/version="1.0"
run/main_scene="res://scenes/mp_lobby.tscn"

[autoload]
ModMain="*res://scripts/mod_main.gd"
"""
    with open(project_file, 'w') as f:
        f.write(project_content)

    # Run Godot to export PCK
    print(f"Running Godot export...")
    cmd = [
        godot_path,
        '--path', build_dir,
        '--headless',
        '--export-pack', f'PCK Mod {player_count} Players',
        os.path.join(output_dir, f'mod_{player_count}p.pck')
    ]

    result = subprocess.run(cmd, capture_output=True, text=True, timeout=300)
    if result.returncode != 0:
        print(f"ERROR: Godot export failed:")
        print(result.stdout)
        print(result.stderr)
        return False

    print(f"Mod built successfully: {output_dir}/mod_{player_count}p.pck")
    return True

def main():
    parser = argparse.ArgumentParser(description='Build 5-6 Player Mod PCK')
    parser.add_argument('--players', type=int, choices=[5, 6], required=True, help='Player count (5 or 6)')
    parser.add_argument('--godot', default=r'D:\5-6 Buckshot Roulette Mod\tools\godot\Godot_v4.1.1-stable_win64.exe', help='Godot executable path')
    parser.add_argument('--mod-dir', default=r'D:\5-6 Buckshot Roulette Mod\repo\mod', help='Mod source directory')
    parser.add_argument('--output', default=r'D:\5-6 Buckshot Roulette Mod\repo\build', help='Output directory')

    args = parser.parse_args()

    success = build_mod(args.players, args.godot, args.mod_dir, args.output)
    sys.exit(0 if success else 1)

if __name__ == '__main__':
    main()