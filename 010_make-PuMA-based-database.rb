#!/usr/bin/env ruby
require 'optparse'

class Klass
  ORIGDB = "database-orig"
  ORIGHOM   = "#{ORIGDB}/homology-mask/HPV_homology_mask.fasta"
  ORIGMASK  = "#{ORIGDB}/repeat-mask/HPV_mask.fasta"
  ORIGRAW   = "/peta/fserv/share/Genomes/hpv/hpv.fasta"
  PUMAOUT = "/peta/alfa/genetics/Mishima/Analyses/2020-12-21a_HPV/2021-03-01a_PuMA/PuMA-Docker/input_and_output/puma_out"
  FASTATOOLS = "/xcatopt/fasta_tools/bin"
  URR_LENGTH = 20
  QUERY  = "query.temp.fasta"
  GENOME = "genome.temp.fasta"
  attr_reader :opts
  
  def initialize(opts)
    @opts = opts
  end
  
  def run
    Dir["#{PUMAOUT}/HPV*"].sort.each do |hpvd|
      hpv = File.basename(hpvd)
      open(GENOME, "w"){|f|f.puts `#{FASTATOOLS}/fasta_grep #{hpv} #{ORIGRAW}`}
      (URR_LENGTH - 1).downto(1).each do |len|
        urr = File.readlines("#{hpvd}/for_user/genbank_submission/#{hpv}.fsa")[1][0 .. len].downcase
        open(QUERY, "w") do |fout|
          fout.puts ">URR"
          fout.puts urr
        end
        finder = `#{FASTATOOLS}/fasta_find #{QUERY} #{GENOME}`.split("\n")[2]
        next if finder.nil?
        puts "#{hpv}\t#{finder.split(" ")[2]}\t#{urr}"
        break
      end
    end
  end
end

if $0 == __FILE__
  opts = ARGV.getopts("h")
  Klass.new(opts.map{|k,v|[k.to_sym, v]}.to_h).run
end
