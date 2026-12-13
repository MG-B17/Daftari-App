# Run with bundle exec ruby tool/verify_play_bundle.rb <release.aab>.
# The only environment input is the expected SUPABASE_URL.
require "digest"
require "zip"

aab = ARGV.fetch(0)
url = ENV.fetch("SUPABASE_URL").strip
abort "Missing production URL" if url.empty? || url.include?("your-project-ref")
puts "AAB SHA-256: #{Digest::SHA256.file(aab).hexdigest}"

# GNU build IDs survive stripping. References are from the official Flutter
# and Shorebird 3.47.8 arm64 release flutter.jar files, respectively.
STOCK_ID = "098e04d6daaf320c80f3f9de5e686dab7165ba8a"
SHOREBIRD_ID = "8c1a1398c501687b4f722417bc568c93fea106ce"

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
    abort "Invalid ELF notes" if limit > elf.bytesize
    while pos + 12 <= limit
      namesz, descsz, type = elf.unpack("@#{pos}V3")
      name = elf.byteslice(pos + 12, namesz)
      desc = pos + 12 + ((namesz + 3) & ~3)
      abort "Truncated ELF note" if desc + descsz > limit
      return elf.byteslice(desc, descsz).unpack1("H*") if type == 3 && name == "GNU\0"
      pos = desc + ((descsz + 3) & ~3)
    end
  end
  abort "UNVERIFIED: missing GNU engine build ID"
end

Zip::File.open(aab) do |zip|
  config = zip.find_entry("base/assets/flutter_assets/shorebird.yaml")
  abort "Missing Shorebird asset" unless config && !config.get_input_stream.read.strip.empty?
  apps = zip.glob("base/lib/*/libapp.so")
  abort "No release Dart libraries" if apps.empty?
  apps.each do |app|
    abort "Missing production URL in #{app.name}" unless app.get_input_stream.read.include?(url.b)
  end
  engine = zip.find_entry("base/lib/arm64-v8a/libflutter.so")
  abort "UNVERIFIED: ARM64 release engine missing" unless engine
  id = arm64_build_id(engine.get_input_stream.read)
  puts "ARM64 engine GNU build ID: #{id}"
  abort "Stock Flutter 3.47.8 engine detected" if id == STOCK_ID
  abort "UNVERIFIED: engine differs from pinned Shorebird 3.47.8" unless id == SHOREBIRD_ID
  puts "Verified Shorebird 3.47.8 engine, configuration asset and production URL for #{apps.size} ABIs"
end
