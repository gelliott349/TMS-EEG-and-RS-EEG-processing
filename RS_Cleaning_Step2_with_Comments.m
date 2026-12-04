%add path and set directory
addpath('C:\Program Files\eeglab2025.1.0')
cd('C:\your path\SUBID')

%load dataset (may not be neccessary if eeglab still open)
eeglab
EEG = pop_loadset('filename','SUBID_ref_loc_filt.set','filepath','C:\\yourpath\\SUBID\\');
[ALLEEG, EEG, CURRENTSET] = eeg_store( ALLEEG, EEG, 0 );
eeglab redraw;

%isolate EO condition (1) or EC condition (2)
EEG = pop_epoch( EEG, {  '1/2'  }, [2  422], 'newname', 'SUBID_ref_loc_filt_EO/EC', 'epochinfo', 'yes');

%baseline correct
EEG = pop_rmbase( EEG, [],[]);
EEG.setname='SUBID_ref_loc_filt_EO/EC_BC';
EEG = pop_saveset( EEG, 'filename','SUBID_ref_loc_filt_EO/EC_BC.set','filepath','C:\\yourpath\\SUBID');

keyboard %remove periods of bad data

%run ICA and MARA
EEG = pop_runica(EEG, 'icatype', 'runica', 'extended',1,'rndreset','yes','interrupt','on');
pop_selectcomps(EEG, [1:20] );
EEG.setname='SUBID_ref_loc_filt_EO/EC_BC_ICA';
EEG = pop_saveset( EEG, 'filename','SUBID_ref_loc_filt_EO/EC_BC_ICA.set','filepath','C:\\yourpath\\SUBID');
pop_processMARA ( ALLEEG,EEG,CURRENTSET )
eeglab redraw;

keyboard %visually check MARA classifications and remove artifactual components

%remove EOG
EEG = pop_select( EEG, 'rmchannel',{'HEOG','HEOG','HEOG','HEOG','VEOG','VEOG','VEOG','VEOG'});
[ALLEEG EEG CURRENTSET] = pop_newset(ALLEEG, EEG, 2,'setname','SUBID_ref_loc_filt_EO/EC_BC_ICA_pruned_scalp','savenew','SUBID_ref_loc_filt_EO/EC_BC_ICA_pruned_scalp','gui','off'); 
eeglab redraw;
save ('SUBID_EO/EC_CLEANED.mat',"EEG")