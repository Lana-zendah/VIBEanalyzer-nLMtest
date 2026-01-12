class ReportPdfService
  require 'prawn'
  require 'kramdown'

  def self.generate(report)
    Prawn::Document.new(page_size: 'A4', margin: [50, 50, 50, 50]) do |pdf|
      # Header
      pdf.font "Helvetica"
      pdf.text "VIBEanalyzer - Analysis Report", size: 10, color: "666666", align: :right
      pdf.move_down 20

      # Title
      pdf.text "Project: #{report.project.name}", size: 18, style: :bold
      pdf.text "Generated on: #{report.created_at.strftime('%Y-%m-%d %H:%M')}", size: 10, color: "666666"
      pdf.move_down 30

      # Parse Markdown
      # We'll do a simple conversion. For more complex ones, a full MD-to-Prawn converter is better.
      # But since we have GFM tables, we'll manually handle them or use kramdown nodes.
      doc = Kramdown::Document.new(report.content)
      
      doc.root.children.each do |child|
        case child.type
        when :header
          size = case child.options[:level]
                 when 1 then 16
                 when 2 then 14
                 else 12
                 end
          pdf.text child.children.first.value, size: size, style: :bold
          pdf.move_down 10
        when :p
          text = extract_text(child)
          pdf.text text, size: 11, inline_format: true
          pdf.move_down 15
        when :table
          rows = []
          child.children.each do |tbody|
            tbody.children.each do |tr|
              row = tr.children.map { |td| extract_text(td) }
              rows << row
            end
          end
          
          if rows.any?
            pdf.table(rows, header: true, width: pdf.bounds.width) do
              rows(0).font_style = :bold
              rows(0).background_color = "f0f0f0"
              self.row_colors = ["ffffff", "f9f9f9"]
              self.header = true
              self.cells.border_width = 0.5
              self.cells.padding = [5, 5, 5, 5]
            end
            pdf.move_down 20
          end
        when :blank
          # skip
        else
          # Fallback for code blocks etc
          if child.type == :codeblock
             pdf.font "Courier" do
               pdf.text child.value, size: 9, color: "333333"
             end
             pdf.move_down 15
          end
        end
      end

      # Footer
      pdf.number_pages "Page <page> of <total>", at: [pdf.bounds.right - 100, 0], align: :right, size: 8
    end.render
  end

  private

  def self.extract_text(node)
    text = ""
    node.children.each do |c|
      if c.type == :text
        text += c.value
      elsif c.type == :strong
        text += "<b>#{extract_text(c)}</b>"
      elsif c.type == :em
        text += "<i>#{extract_text(c)}</i>"
      elsif c.type == :link
        text += "<u>#{extract_text(c)}</u>"
      elsif c.children.any?
        text += extract_text(c)
      end
    end
    text
  end
end
