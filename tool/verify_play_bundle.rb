# Run with bundle exec ruby tool/verify_play_bundle.rb <release.aab>.
# The only environment input is the expected SUPABASE_URL.
require "digest"
require "zip"

aab = ARGV.fetch(0)
url = ENV.fetch("SUPABASE_URL").strip
abort "Missing production URL" if url.empty? || url.include?("your-project-ref")
puts "AAB SHA-256: #{Digest::SHA256.file(aab).hexdigest}"

source_config_path = File.expand_path("../shorebird.yaml", __dir__)
abort "Missing repository shorebird.yaml" unless File.exist?(source_config_path)
expected_app_id = File.read(source_config_path)[/^\s*app_id:\s*([^\s#]+)/, 1]
abort "Missing app_id in shorebird.yaml" if expected_app_id.nil? || expected_app_id.empty?

# GNU build IDs survive stripping. References are from the official Flutter
# and Shorebird 3.47.8 arm64 and armeabi-v7a release flutter.jar files, respectively.
STOCK_ARM64_ID = "098e04d6daaf320c80f3f9de5e686dab7165ba8a"
SHOREBIRD_ARM64_ID = "8c1a1398c501687b4f722417bc568c93fea106ce"
STOCK_ARMV7_ID = "f7cb49be5c9d07cb8634eca1ba37ae02a019bc71"
SHOREBIRD_ARMV7_ID = "1bec38853883fc995c6322689ff408babbce9343"

def gnu_build_id_from_note(elf, pos, limit)
  abort "Invalid ELF notes" if limit > elf.bytesize
  while pos + 12 <= limit
    namesz, descsz, type = elf.unpack("@#{pos}V3")
    name = elf.byteslice(pos + 12, namesz)
    desc = pos + 12 + ((namesz + 3) & ~3)
    abort "Truncated ELF note" if desc + descsz > limit
    return elf.byteslice(desc, descsz).unpack1("H*") if type == 3 && name == "GNU\0"
    pos = desc + ((descsz + 3) & ~3)
  end
  nil
end

def arm64_build_id(elf)
  abort "Expected a little-endian AArch64 ELF64 engine" unless
    elf.start_with?("\x7fELF\x02\x01".b) && elf.unpack1("@18v") == 183
  offset = elf.unpack1("@32Q<")
  entry_size, count = elf.unpack("@54v2")
  count.times do |i|
    header = offset + i * entry_size
    next unless elf.unpack1("@#{header}V") == 4 # PT_NOTE
    pos = elf.unpack1("@#{header + 8}Q<")
    limit = pos + elf.unpack1("@#{header + 32}Q<")
    id = gnu_build_id_from_note(elf, pos, limit)
    return id if id
  end
  abort "UNVERIFIED: missing GNU engine build ID (arm64-v8a)"
end

def armv7_build_id(elf)
  abort "Expected a little-endian ARM ELF32 engine" unless
    elf.start_with?("\x7fELF\x01\x01".b) && elf.unpack1("@18v") == 40
  offset = elf.unpack1("@28V")
  entry_size, count = elf.unpack("@42v2")
  count.times do |i|
    header = offset + i * entry_size
    next unless elf.unpack1("@#{header}V") == 4 # PT_NOTE
    pos = elf.unpack1("@#{header + 4}V")
    limit = pos + elf.unpack1("@#{header + 16}V")
    id = gnu_build_id_from_note(elf, pos, limit)
    return id if id
  end
  abort "UNVERIFIED: missing GNU engine build ID (armeabi-v7a)"
end

Zip::File.open(aab) do |zip|
  config = zip.find_entry("base/assets/flutter_assets/shorebird.yaml")
  bundled_config = config ? config.get_input_stream.read : ""
  abort "Missing Shorebird asset" if bundled_config.strip.empty?
  abort "Bundled shorebird.yaml missing expected app_id" unless
    bundled_config.match?(/^\s*app_id:\s*#{Regexp.escape(expected_app_id)}(?:\s|#|\z)/)

  apps = zip.glob("base/lib/*/libapp.so")
  abort "No release Dart libraries" if apps.empty?
  apps.each do |app|
    abort "Missing production URL in #{app.name}" unless app.get_input_stream.read.include?(url.b)
  end

  arm64_engine = zip.find_entry("base/lib/arm64-v8a/libflutter.so")
  abort "UNVERIFIED: ARM64 release engine missing" unless arm64_engine
  arm64_id = arm64_build_id(arm64_engine.get_input_stream.read)
  puts "ARM64 engine GNU build ID: #{arm64_id}"
  abort "Stock Flutter 3.47.8 arm64-v8a engine detected" if arm64_id == STOCK_ARM64_ID
  abort "UNVERIFIED: arm64-v8a engine differs from pinned Shorebird 3.47.8" unless arm64_id == SHOREBIRD_ARM64_ID

  armv7_engine = zip.find_entry("base/lib/armeabi-v7a/libflutter.so")
  abort "UNVERIFIED: ARMv7 release engine missing" unless armv7_engine
  armv7_id = armv7_build_id(armv7_engine.get_input_stream.read)
  puts "ARMv7 engine GNU build ID: #{armv7_id}"
  abort "Stock Flutter 3.47.8 armeabi-v7a engine detected" if armv7_id == STOCK_ARMV7_ID
  abort "UNVERIFIED: armeabi-v7a engine differs from pinned Shorebird 3.47.8" unless armv7_id == SHOREBIRD_ARMV7_ID

  puts "Verified Shorebird 3.47.8 engines (arm64-v8a, armeabi-v7a), shorebird.yaml app_id, and production URL for #{apps.size} ABIs"
end
