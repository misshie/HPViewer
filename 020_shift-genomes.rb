#!/usr/bin/env ruby
require 'optparse'

class Klass
  HRRPOS = "position-URRs.txt"
  ORIGDB = "database-orig"
  NEWDB  = "database"
  FASTAHOM  = "homology-mask/HPV_homology_mask.fasta"
  FASTAMASK = "repeat-mask/HPV_mask.fasta"
  HVGENOME  = "hvgenome.temp.fasta"
  FASTATOOLS = "/xcatopt/fasta_tools/bin"
  attr_reader :opts

  attr_reader :opts
  
  def initialize(opts)
    @opts = opts
  end
  
  def run
    open("#{NEWDB}/#{FASTAHOM}", "w"){|x|}
    open("#{NEWDB}/#{FASTAMASK}", "w"){|x|}
    rows =
      File.readlines(HRRPOS).sort_by{|x|Integer(x.split("\t")[0].sub(/^HPV/, "").sub(/REF\../, ""))}
    rows.each do |row|
      pp row
      hpv, pos, _ = row.chomp.split("\t")
      hvg = `#{FASTATOOLS}/fasta_grep #{hpv} #{ORIGDB}/#{FASTAHOM}`.split("\n")
      hvg[0] = ">#{hpv}"
      open(HVGENOME, "w"){|f|hvg.each{|x|f.puts x}}
      system "#{FASTATOOLS}/fasta_shift -i #{HVGENOME} -p #{pos} >> #{NEWDB}/#{FASTAHOM}"
      hvg = `#{FASTATOOLS}/fasta_grep #{hpv} #{ORIGDB}/#{FASTAMASK}`.split("\n")
      hvg[0] = ">#{hpv}"
      open(HVGENOME, "w"){|f|hvg.each{|x|f.puts x}}
      system "#{FASTATOOLS}/fasta_shift -i #{HVGENOME} -p #{pos} >> #{NEWDB}/#{FASTAMASK}"
    end
  end
end

if $0 == __FILE__
  opts = ARGV.getopts("h")
  Klass.new(opts.map{|k,v|[k.to_sym, v]}.to_h).run
end
