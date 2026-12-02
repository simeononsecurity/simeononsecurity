require 'yaml'

root = File.expand_path('..', __dir__)
config = YAML.safe_load(File.read(File.join(root, '.github/SPONSORS.yml')))
sections = []
config.fetch('Platforms').each do |platforms|
  platforms.each do |platform, users|
    next if users.nil? || users == []

    raise "Expected a list of #{platform} sponsors" unless users.is_a?(Array)
    links = users.map do |user|
      raise "Invalid sponsor username: #{user.inspect}" unless /\A[a-zA-Z0-9_-]+\z/.match?(user.to_s)
      case platform
      when 'GitHub'
        %([<img src="https://github.com/#{user}.png" alt="#{user}" width="145"/>](https://github.com/#{user}))
      when 'Twitch'
        "[![Twitch](https://img.shields.io/badge/#{user}-black?logo=twitch)](https://twitch.tv/#{user})"
      else
        raise "Unsupported sponsor platform: #{platform}"
      end
    end
    sections << "## #{platform} Sponsors\n\n#{links.join("\n")}"
  end
end

readme_path = File.join(root, 'README.md')
readme = File.read(readme_path)
start_marker = '<!-- SPONSORS-LIST:START -->'
end_marker = '<!-- SPONSORS-LIST:END -->'
before, start_tag, tail = readme.partition(start_marker)
_, end_tag, after = tail.partition(end_marker)
abort 'Expected one ordered pair of sponsor markers in README.md' unless
  readme.scan(start_marker).one? && readme.scan(end_marker).one? && !end_tag.empty?

sections.unshift("# #{config.fetch('MainHeading', 'Sponsors')}") unless sections.empty?
updated = before + [start_tag, *sections, end_tag].join("\n") + after
File.write(readme_path, updated) unless updated == readme
