WickedPdf.configure do |config|
  if RUBY_PLATFORM =~ /mswin|mingw/
    # Windows: Attempt to find the binary from the gem
    config.exe_path = Gem.bin_path('wkhtmltopdf-binary', 'wkhtmltopdf') rescue 'wkhtmltopdf'
  else
    # Linux/Mac: Standard path or check gem
    config.exe_path = '/usr/local/bin/wkhtmltopdf'
  end
end
