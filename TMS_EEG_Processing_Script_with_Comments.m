%add paaths and set directory
addpath('C:\Program Files\eeglab2025.1.0\')
cd('C:\your path\SUBID')

%load raw data file
load('C:\your path\SUBID\SUBIDTMS.bdf')

%import into EEGLAB
eeglab
EEG = pop_biosig('C:\your path\SUBID\SUBIDTMS.bdf', 'ref',17);
EEG.setname='SUBID';
EEG = pop_saveset( EEG, 'filename','SUBID.set','filepath','C:\\your path\\SUBID\\');

%re-reference to mastoids
EEG = pop_reref( EEG, [17 18] );
EEG.setname='SUBID_ref';
EEG = pop_saveset( EEG, 'filename','SUBID_ref.set','filepath','C:\\your path\\SUBID\\');

%load channel locations
EEG = pop_editset(EEG, 'chanlocs', 'C:\\your path\\chanlocs.txt');
EEG=pop_chanedit(EEG, {'lookup','standard-10-5-cap385.elp'});
EEG = pop_saveset( EEG, 'filename','SUBID_ref_loc.set','filepath','C:\\your path\\SUBID\\');

%find pulse artifacts
EEG = pop_tesa_findpulse( EEG, 'Cz', 'refract', 3, 'rate', 1000, 'tmsLabel', 'TMS', 'plots', 'off');

%delete first event (recording start)
EEG = pop_editeventvals(EEG,'delete',1);
EEG = pop_saveset( EEG, 'filename','SUBID_ref_loc.set','filepath','C:\\your path\\SUBID\\');

%epoch into trials based on triggers
EEG = pop_epoch( EEG, {  '65520'  }, [-1.5  1.5], 'newname', 'SUBID_ref_loc_epoch', 'epochinfo', 'yes');
EEG = pop_saveset( EEG, 'filename','SUBID_ref_loc_epoch.set','filepath','C:\\your path\\SUBID\\');

%correct trigger latency
EEG = pop_tesa_fixevent( EEG, 'Cz', [-1 1], '65520', 'refract', 3, 'rate', 1000 );
[ALLEEG EEG CURRENTSET] = pop_newset(ALLEEG, EEG, 1,'setname','SUBID_ref_loc_epochs','savenew','SUBID_ref_loc_epochs','gui','off'); 
keyboard

%isolate last 100 trials (SP)
F = length(EEG.epoch)
G = F-100
EEG = pop_select( EEG, 'rmtrial',[1:G] );
[ALLEEG EEG CURRENTSET] = pop_newset(ALLEEG, EEG, 1,'setname','SUBID_ref_loc_epochs_SP','savenew','SUBID_ref_loc_epochs_SP','gui','off'); 
EEG = pop_saveset( EEG, 'filename','SUBID_ref_loc_epochs_SP.set','filepath','C:\\your path\\SUBID\\');

%remove baseline
EEG = pop_rmbase( EEG,[]);
[ALLEEG EEG CURRENTSET] = pop_newset(ALLEEG, EEG, 1,'setname','SUBID_ref_loc_epochs_SP_dm','savenew','SUBID_ref_loc_epochs_SP_dm','gui','off'); 
eeglab redraw

keyboard %remove bad trials and noisy electrodes (if any channels removed, switch scripts)

%remove pulse artifact
EEG = pop_tesa_removedata( EEG, [-2 10] );
[ALLEEG EEG CURRENTSET] = pop_newset(ALLEEG, EEG, 2,'setname','SUBID_ref_loc_epochs_SP_dm_art','savenew','SUBID_ref_loc_epochs_SP_dm_art','gui','off'); 

%run ICA
EEG = pop_tesa_fastica( EEG, 'approach', 'symm', 'g', 'tanh', 'stabilization', 'off' );
[ALLEEG EEG CURRENTSET] = pop_newset(ALLEEG, EEG, 3,'setname','SUBID_ref_loc_epochs_SP_dm_art_ICA','savenew','SUBID_ref_loc_epochs_SP_dm_art_ICA','gui','off'); 

keyboard %TESA component class and pruning

%expand artifact removal period
EEG = pop_tesa_removedata( EEG, [-2 15] );
[ALLEEG EEG CURRENTSET] = pop_newset(ALLEEG, EEG, 4,'setname','SUBID_ref_loc_epochs_SP_dm_art_ICA_pru_art','savenew','SUBID_ref_loc_epochs_SP_dm_art_ICA_pru_art','gui','off'); 

%interpolate artifact
EEG = pop_tesa_interpdata( EEG, 'cubic', [2 2] );
[ALLEEG EEG CURRENTSET] = pop_newset(ALLEEG, EEG, 5,'setname','SUBID_ref_loc_epochs_SP_dm_art_ICA_pru_art_int','savenew','SUBID_ref_loc_epochs_SP_dm_art_ICA_pru_art_int','gui','off'); 

%downsample
EEG = pop_resample( EEG, 512);
[ALLEEG EEG CURRENTSET] = pop_newset(ALLEEG, EEG, 6,'setname','SUBID_ref_loc_epochs_SP_dm_art_ICA_pru_art_int_ds','savenew','SUBID_ref_loc_epochs_SP_dm_art_ICA_pru_art_int_ds','gui','off'); 

%filter
EEG = pop_eegfiltnew(EEG, 'locutoff',1,'hicutoff',50); 
[ALLEEG EEG CURRENTSET] = pop_newset(ALLEEG, EEG, 7,'setname','SUBID_ref_loc_epochs_SP_dm_art_ICA_pru_art_int_ds_filt','savenew','SUBID_ref_loc_epochs_SP_dm_art_ICA_pru_art_int_ds_filt','gui','off'); 

%remove artifact
EEG = pop_tesa_removedata( EEG, [-2 15] );
[ALLEEG EEG CURRENTSET] = pop_newset(ALLEEG, EEG, 8,'setname','SUBID_ref_loc_epochs_SP_dm_art_ICA_pru_art_int_ds_filt_art','savenew','SUBID_ref_loc_epochs_SP_dm_art_ICA_pru_art_int_ds_filt_art','gui','off'); 

%run another ICA
EEG = pop_tesa_fastica( EEG, 'approach', 'symm', 'g', 'tanh', 'stabilization', 'off' );
[ALLEEG EEG CURRENTSET] = pop_newset(ALLEEG, EEG, 9,'setname','SUBID_ref_loc_epochs_SP_dm_art_ICA_pru_art_int_ds_filt_art_ICA','savenew','SUBID_ref_loc_epochs_SP_dm_art_ICA_pru_art_int_ds_filt_art_ICA','gui','off'); 
eeglab redraw;

keyboard %MARA and pruning

%remove EOG
EEG = pop_select( EEG, 'rmchannel',{'HEOG','HEOG','HEOG','HEOG','VEOG','VEOG','VEOG','VEOG'});
[ALLEEG EEG CURRENTSET] = pop_newset(ALLEEG, EEG, 10,'setname','SUBID_ref_loc_epochs_SP_dm_art_ICA_pru_art_int_ds_filt_art_ICA_pru_scalp','savenew','SUBID_ref_loc_epochs_SP_dm_art_ICA_pru_art_int_ds_filt_art_ICA_pru_scalp','gui','off'); 

%baseline correct using pre-pulse period
EEG = pop_rmbase( EEG, [-999.9023 -2] ,[]);
[ALLEEG EEG CURRENTSET] = pop_newset(ALLEEG, EEG, 11,'setname','SUBID_ref_loc_epochs_SP_dm_art_ICA_pru_art_int_ds_filt_art_ICA_pru_scalp_dm','savenew','SUBID_ref_loc_epochs_SP_dm_art_ICA_pru_art_int_ds_filt_art_ICA_pru_scalp_dm','gui','off'); 

%remove artifact
EEG = pop_tesa_removedata( EEG, [-2 15] );
[ALLEEG EEG CURRENTSET] = pop_newset(ALLEEG, EEG, 12,'setname','SUBID_ref_loc_epochs_SP_dm_art_ICA_pru_art_int_ds_filt_art_ICA_pru_scalp_dm_art','savenew','SUBID_ref_loc_epochs_SP_dm_art_ICA_pru_art_int_ds_filt_art_ICA_pru_scalp_dm_art','gui','off'); 
eeglab redraw;
