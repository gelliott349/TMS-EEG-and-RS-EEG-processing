%add path and set directory
addpath('C:\Program Files\eeglab2025.1.0\')
cd('C:\your path\SUBID')

%load entire raw dataset into EEGLAB
eeglab
EEG = pop_biosig('C:\your path\SUBID\SUBID.bdf', 'ref',17);
EEG.setname='SUBID';
EEG = pop_saveset( EEG, 'filename','SUBID.set','filepath','C:\\yourpath\\SUBID');

%re-reference to mastoids
EEG = pop_reref( EEG, [17 18] );
EEG.setname='SUBID_ref';

%load channel locations
EEG = pop_editset(EEG, 'chanlocs', 'C:\\your path\\chanlocs.txt');
EEG=pop_chanedit(EEG, {'lookup','standard-10-5-cap385.elp'});
figure; topoplot([],EEG.chanlocs, 'style', 'blank',  'electrodes', 'labelpoint', 'chaninfo', EEG.chaninfo);
EEG.setname='SUBID_ref_loc';
EEG = pop_saveset( EEG, 'filename','SUBID_ref_loc.set','filepath','C:\\yourpath\\SUBID');

%BP and notch filters
EEG = pop_eegfiltnew(EEG, 'locutoff',1,'hicutoff',100)
EEG = pop_eegfiltnew(EEG, 'locutoff',58,'hicutoff',62,'revfilt',1,'plotfreqz',1);
EEG = pop_saveset( EEG, 'filename','SUBID_ref_loc_filt.set','filepath','C:\\yourpath\\SUBID');
eeglab redraw