#!/usr/bin/env ruby
require 'optparse'

class Klass
  FASTA0 = "/peta/fserv/share/Genomes/hpv/hpv.fasta"
  FASTA1 = "hpv-realig.fasta"
  URRPOS = "position-URRs.txt"
  TEMP = "temp.fasta"
  FASTATOOLS = "/xcatopt/fasta_tools/bin"
  attr_reader :opts
  
  def initialize(opts)
    @opts = opts
  end
  
  def run
    open(FASTA1, "w"){|x|}
    rows =
      File.readlines(URRPOS).sort_by{|x|Integer(x.split("\t")[0][3..-6])}
    rows.each do |row|
      pp row
      hpv, pos, _ = row.chomp.split("\t")
      hvg = `#{FASTATOOLS}/fasta_grep #{hpv} #{FASTA0}`.split("\n")
      hvg[0] = ">#{hpv}"
      open(TEMP, "w"){|f|hvg.each{|x|f.puts x}}
      system "#{FASTATOOLS}/fasta_shift -i #{TEMP} -p #{pos} >> #{FASTA1}"
    end
  end
end

if $0 == __FILE__
  opts = ARGV.getopts("h")
  Klass.new(opts.map{|k,v|[k.to_sym, v]}.to_h).run
end
