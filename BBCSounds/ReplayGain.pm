package Plugins::BBCSounds::ReplayGain;

#  This program is free software; you can redistribute it and/or modify
#  it under the terms of the GNU General Public License as published by
#  the Free Software Foundation; either version 3 of the License, or
#  (at your option) any later version.
#
#  This program is distributed in the hope that it will be useful,
#  but WITHOUT ANY WARRANTY; without even the implied warranty of
#  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#  GNU General Public License for more details.
#
#  You should have received a copy of the GNU General Public License
#  along with this program; if not, see <https://www.gnu.org/licenses/>.

use strict;
use utf8;

use Exporter::Lite;
use Slim::Utils::Log qw(logger);

our @EXPORT = qw(getReplayGainForStation);

my $log = logger('plugin.bbcsounds');


# BBC Sounds Audio Quality Information & Standards
# (https://www.bbc.co.uk/commissioning/radio/documents/technicalspecificationradiojuly2022_v01.7.pdf)
# is somewhat helpful in suggesting suitable values for each station.
#
# Note, -18 LUFS corresponds to a Replay Gain of 0.
sub getReplayGainForStation {
	my $station = shift;
	my $replay_gain = do {
		if ( $station =~ m/^(?:BBC )?Radio 3$/ ) {
			# Appendix 3, Live Service Loudness, implies a ReplayGain of +9
			# for this, but that sounded way too loud to me, so perhaps
			# that's out of date.  Section 3.6.6 mentions an interim target
			# of -20 LUFS for Radio 3, so let's assume that.
			2;
		}
		elsif ( $station =~ m/
			                     ^
			                     (?:BBC\ )?
			                     (?:
				                     Live\ News |
				                     Radio\ (?:
					                     4 |
					                     Cymru (?: 2)? |
					                     Foyle |
                                         nan\ Gàidheal |
					                     Orkney |
					                     Scotland |
					                     Shetland |
					                     Ulster |
					                     Wales
				                     ) (?:\ Extra)? |
				                     World\ Service
			                     )
			                     $
		                     /x ) {
			# Appendix 3 reports around -18 LUFS for speech stations
			# (which happens to be the ReplayGain reference volume).
			# Radio 5 Live sounds louder to me, so I don't include it
			# here.
			0;
		}
		elsif ( $station eq 'CBeebies Radio' ) {
			5;
		}
		else {
			# Appendix 3 reports around -14 LUFS for pop music stations.
			# It doesn't mention local radio, but that sounds a similar
			# volume to me.
			-4;
		}
	};

	$log->debug("Assuming a ReplayGain of $replay_gain for station $station");
	return $replay_gain;
}

1;
