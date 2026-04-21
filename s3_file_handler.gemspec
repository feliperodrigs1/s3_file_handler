# frozen_string_literal: true

require_relative "lib/s3_file_handler/version"

Gem::Specification.new do |spec|
  spec.name = "s3_file_handler"
  spec.version = S3FileHandler::VERSION
  spec.authors = ["Felipe Rodrigues"]
  spec.email = ["feliperodrigsp@gmail.com"]

  spec.summary = "Gem to manipulate files and buckets in AWS S3."
  spec.description = "A simple and modern interface to create, delete and manage Amazon S3 buckets and files."
  spec.homepage = "https://github.com/feliperodrigs1/s3_file_handler"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.0.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["bug_tracker_uri"] = "#{spec.homepage}/issues"
  spec.metadata["changelog_uri"]   = "#{spec.homepage}/blob/main/CHANGELOG.md"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ test/ spec/ features/ .git .github appveyor Gemfile])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  # Uncomment to register a new dependency of your gem
  # spec.add_dependency "example-gem", "~> 1.0"

  spec.add_dependency "aws-sdk-s3", "~> 1.120"
  spec.add_dependency "rexml", "~> 3.2"
  spec.add_dependency "csv", "~> 3.2"

  # For more information and examples about making a new gem, check out our
  # guide at: https://bundler.io/guides/creating_gem.html
end
