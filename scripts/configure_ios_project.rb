#!/usr/bin/env ruby
# Configures ios/Runner.xcodeproj on cloud macOS runners so Windows developers
# never need Xcode to link custom Swift channels or generate AppIcon sizes.

require 'fileutils'
require 'xcodeproj'

bundle_id = ARGV[0] || 'com.myname.mediahub'
project_path = File.expand_path('../ios/Runner.xcodeproj', __dir__)

unless File.exist?(project_path)
  abort("ERROR: #{project_path} not found. Run flutter create --platforms=ios . first.")
end

# 1. Generate all required iOS AppIcon sizes & LaunchIcon from the master 1024x1024 PNG
appicon_dir = File.expand_path('../ios/Runner/Assets.xcassets/AppIcon.appiconset', __dir__)
master_icon = File.join(appicon_dir, 'Icon-App-1024x1024@1x.png')

if File.exist?(master_icon)
  icon_sizes = {
    'Icon-App-20x20@2x.png' => 40,
    'Icon-App-20x20@3x.png' => 60,
    'Icon-App-29x29@2x.png' => 58,
    'Icon-App-29x29@3x.png' => 87,
    'Icon-App-40x40@2x.png' => 80,
    'Icon-App-40x40@3x.png' => 120,
    'Icon-App-60x60@2x.png' => 120,
    'Icon-App-60x60@3x.png' => 180,
    'Icon-App-76x76@1x.png' => 76,
    'Icon-App-76x76@2x.png' => 152,
    'Icon-App-83.5x83.5@2x.png' => 167
  }

  icon_sizes.each do |filename, px|
    out_file = File.join(appicon_dir, filename)
    system('sips', '-z', px.to_s, px.to_s, master_icon, '--out', out_file, out: File::NULL, err: File::NULL)
  end

  launch_dir = File.expand_path('../ios/Runner/Assets.xcassets/LaunchIcon.imageset', __dir__)
  FileUtils.mkdir_p(launch_dir)
  { 'LaunchIcon@1x.png' => 120, 'LaunchIcon@2x.png' => 240, 'LaunchIcon@3x.png' => 360 }.each do |filename, px|
    out_file = File.join(launch_dir, filename)
    system('sips', '-z', px.to_s, px.to_s, master_icon, '--out', out_file, out: File::NULL, err: File::NULL)
  end

  # Ensure the ios-marketing 1024x1024 slot is exact 1024x1024 PNG
  system('sips', '-z', '1024', '1024', master_icon, '--out', master_icon, out: File::NULL, err: File::NULL)
  puts 'Generated complete iOS AppIcon.appiconset and LaunchIcon.imageset PNG assets via sips.'
else
  warn "WARNING: Master app icon not found at #{master_icon}"
end

# 2. Configure Runner.xcodeproj Swift sources and iOS 15.0 build settings
project = Xcodeproj::Project.open(project_path)
runner_target = project.targets.find { |t| t.name == 'Runner' }
abort('ERROR: Runner target not found in Runner.xcodeproj') unless runner_target

runner_group = project.main_group.find_subpath('Runner', true)

swift_files = [
  'AudioConverterChannel.swift',
  'MusicLibraryChannel.swift',
  'NativePipPlayerView.swift'
]

swift_files.each do |filename|
  file_path = File.expand_path("../ios/Runner/#{filename}", __dir__)
  unless File.exist?(file_path)
    abort("ERROR: Missing expected Swift file: #{file_path}")
  end

  file_ref = runner_group.files.find { |f| f.path == filename } || runner_group.new_file(filename)
  already_in_build = runner_target.source_build_phase.files_references.any? { |r| r.path == filename }
  unless already_in_build
    runner_target.source_build_phase.add_file_reference(file_ref, true)
    puts "Added #{filename} to Runner Compile Sources build phase."
  end
end

# Register empty entitlements file (safe for free Apple IDs — no paid capabilities)
entitlements_name = 'Runner.entitlements'
entitlements_path = File.expand_path("../ios/Runner/#{entitlements_name}", __dir__)
if File.exist?(entitlements_path)
  runner_group.files.find { |f| f.path == entitlements_name } || runner_group.new_file(entitlements_name)
end

disable_signing = lambda do |settings|
  settings.delete_if do |key, _|
    key.start_with?('CODE_SIGN_IDENTITY') ||
      key.start_with?('PROVISIONING_PROFILE') ||
      key.start_with?('DEVELOPMENT_TEAM') ||
      key == 'CODE_SIGN_ENTITLEMENTS'
  end
  settings['CODE_SIGN_STYLE'] = 'Manual'
  settings['CODE_SIGNING_ALLOWED'] = 'NO'
  settings['CODE_SIGNING_REQUIRED'] = 'NO'
  settings['CODE_SIGN_IDENTITY'] = ''
  settings['EXPANDED_CODE_SIGN_IDENTITY'] = ''
  settings['DEVELOPMENT_TEAM'] = ''
  settings['PROVISIONING_PROFILE_SPECIFIER'] = ''
end

# Switch Xcode TargetAttributes off Automatic signing so CI never requests a Team
target_attrs = project.root_object.attributes['TargetAttributes']
if target_attrs.is_a?(Hash)
  target_attrs.each_value do |attrs|
    next unless attrs.is_a?(Hash)
    attrs['ProvisioningStyle'] = 'Manual'
    attrs.delete('DevelopmentTeam')
  end
end

project.targets.each do |target|
  target.build_configurations.each do |config|
    settings = config.build_settings
    settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
    settings['SWIFT_VERSION'] = '5.0'
    settings['ENABLE_BITCODE'] = 'NO'
    disable_signing.call(settings)
  end
end

runner_target.build_configurations.each do |config|
  settings = config.build_settings
  settings['PRODUCT_BUNDLE_IDENTIFIER'] = bundle_id
  settings['ASSETCATALOG_COMPILER_APPICON_NAME'] = 'AppIcon'
  settings['ASSETCATALOG_COMPILER_INCLUDE_ALL_APPICON_ASSETS'] = 'YES'
end

project.build_configurations.each do |config|
  settings = config.build_settings
  settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
  disable_signing.call(settings)
end

project.save
puts "Configured Runner.xcodeproj with bundle ID #{bundle_id}, unsigned CI signing settings, AppIcon, and iOS 15.0 target."
