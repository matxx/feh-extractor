# frozen_string_literal: true

require 'aws-sdk-s3'
require 'tmpdir'

RSpec.describe FehExtractor::Exports::Images do
  subject(:images) { described_class.new('high', json_dir, assets_dir:) }

  let(:root) { Dir.mktmpdir }
  let(:json_dir) { File.join(root, 'json') }
  let(:assets_dir) { File.join(root, 'assets') }
  let(:client) { instance_double(Aws::S3::Client, put_object: nil) }

  def folders = %w[ch01_00_Marth_M_Normal ch01_00_Marth_M_NormalEX01]
  def sheets = %w[Skill_Passive2.png Skill_Passive10.png RealTimePvP/Skill_Captain1.png]

  def webp(content) = "RIFF\x00\x00\x00\x00WEBP#{content}"

  def write(path, content = webp(path))
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, content)
  end

  before do
    write(File.join(json_dir, 'files/assets/Common/SRPG/Person/00_first.json'),
          JSON.dump([{ 'face_folder' => folders.first }, { 'face_folder' => nil }]),)
    folders.product(described_class::FACE_FILES) do |folder, file|
      write(File.join(assets_dir, 'Common/Face', folder, file))
    end
    write(File.join(assets_dir, 'Common/Face/ch99_00_Enemy_M_Normal/Face.png'))
    described_class::SHEETS.each { |sheet| write(File.join(assets_dir, sheet)) }
    (sheets + %w[Status.png RealTimePvP/RealTimePvP_UI01.png]).each do |sheet|
      write(File.join(assets_dir, 'Common/UI', sheet), webp(sheet))
    end
    object = Struct.new(:key, :etag)
    uploaded = [
      object.new('assets/high/Common/UI/Skill_Passive2.png', %("#{Digest::MD5.hexdigest(webp('Skill_Passive2.png'))}")),
      object.new('assets/high/Common/UI/Skill_Passive10.png', '"stale"'),
    ]
    # the SDK returns an enumerator of the pages
    pages = [Struct.new(:contents).new(uploaded)].each
    allow(client).to receive(:list_objects_v2).and_return(Struct.new(:each_page).new(pages))
  end

  after { FileUtils.rm_rf(root) }

  it 'selects the hero faces, the resplendent ones and the sheets without .plist' do
    expect(images.paths).to eq(
      folders.product(described_class::FACE_FILES).map { |folder, file| "Common/Face/#{folder}/#{file}" } +
        sheets.map { |sheet| "Common/UI/#{sheet}" } + described_class::SHEETS,
    )
  end

  it 'lists the images not found' do
    File.delete(File.join(assets_dir, 'Common/Face', folders.first, 'BtlFace_C.png'))
    images.paths
    expect(images.missing).to eq(["Common/Face/#{folders.first}/BtlFace_C.png"])
  end

  it 'searches the files missing from the data folder in the APK' do
    face = "Common/Face/#{folders.first}/Face.png"
    File.delete(File.join(assets_dir, face))
    write(File.join(root, 'apk', face))
    expect(described_class.new('high', json_dir, assets_dir:, apk_assets_dir: File.join(root, 'apk')).paths)
      .to include(face)
  end

  it 'searches the numbered sheets in the APK too, without duplicates' do
    sheets = %w[Skill_Captain1.png Skill_Captain2.png].map { |sheet| "Common/UI/RealTimePvP/#{sheet}" }
    sheets.each { |sheet| write(File.join(root, 'apk', sheet)) }
    paths = described_class.new('high', json_dir, assets_dir:, apk_assets_dir: File.join(root, 'apk')).paths
    expect(paths.grep(/Skill_Captain/)).to eq(sheets)
  end

  it 'rejects an unknown quality' do
    expect { described_class.new('medium', json_dir, assets_dir:) }.to raise_error(ArgumentError)
  end

  it 'skips the files already uploaded unchanged' do
    expect(images.upload(bucket: 'b', client:)).to eq(images.paths - ['Common/UI/Skill_Passive2.png'])
  end

  it 'uploads under assets/<quality>/' do
    images.upload(bucket: 'b', client:)
    expect(client).to have_received(:put_object)
      .with(hash_including(key: 'assets/high/Common/UI/Skill_Passive10.png'))
  end

  {
    'image/webp' => "RIFF\xA4\x23\x00\x00WEBPVP8X",
    'image/png' => "\x89PNG\r\n\x1A\n",
    'image/jpeg' => "\xFF\xD8\xFF\xE0",
  }.each do |content_type, content|
    it "uploads with the content type of the content: #{content_type}" do
      path = 'Common/UI/Skill_Passive10.png'
      write(File.join(assets_dir, path), content)
      images.upload(bucket: 'b', client:, to_upload: [path])
      expect(client).to have_received(:put_object).with(hash_including(content_type:))
    end
  end

  it 'rejects a file which is not an image' do
    path = 'Common/UI/Skill_Passive10.png'
    write(File.join(assets_dir, path), 'text')
    expect { images.upload(bucket: 'b', client:, to_upload: [path]) }.to raise_error(/unknown image format/)
  end

  it 'uploads the files already uploaded when asked for all the paths' do
    images.upload(bucket: 'b', client:, to_upload: images.paths)
    expect(client).to have_received(:put_object).exactly(images.paths.size).times
  end

  it 'uploads nothing in a dry run' do
    images.upload(bucket: 'b', client:, dry_run: true)
    expect(client).not_to have_received(:put_object)
  end
end
