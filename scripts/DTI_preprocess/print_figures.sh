#!/bin/bash
clear

# Subjects' filename
filename='./subjects_txt_files/repeat.txt'

# flags
dwi_preprocessing_flag=0
t1_preprocessing_flag=0
segmentation_flag=0
registration_flag=0
tractography_flag=1

# overwrite
force='-force'

######
# Folders of interest
path_figs=../../figs/check


# Create figs folders
if [ ! -d "${path_figs}/" ];then
mkdir -p ${path_figs}/
fi


# Go through each subject
while read -r subject; 
do


# dwi_pprerocessing
if [ "${dwi_preprocessing_flag}" == 1 ];then





# Create the folder
if [ ! -d "${path_figs}/s2a_DWI_preprocessing/" ];then
	mkdir ${path_figs}/s2a_DWI_preprocessing/
fi

# Create a temp folder to download the images
if [ ! -d "./tmp" ];then
	mkdir -p ./tmp
fi
# Open a SSH connection and download the images
sshpass -f ~/.cesvima_password \
scp t192950@magerit.cesvima.upm.es:/media/beegfs/home/t192/t192950/StructuralFC/data/DWI/${subject}/preprocess/${subject}_dwi_den_gibbs_preproc_bias_reoriented.nii \
./tmp/${subject}_dwi_den_gibbs_preproc_bias_reoriented.nii

# Extract the preprocessed b0
mrconvert ${force} ./tmp/${subject}_dwi_den_gibbs_preproc_bias_reoriented.nii \
-coord 3 0 -axes 0,1,2 \
./tmp/${subject}_dwi_den_gibbs_preproc_bias_reoriented_b0.nii.gz

# mrview
mrview ${force} -quiet \
-load ./tmp/${subject}_dwi_den_gibbs_preproc_bias_reoriented_b0.nii.gz \
-mode 2 -capture.folder ${path_figs}/s2a_DWI_preprocessing/ -capture.grab \
-exit
		
# Change the stander mrview-name of the file
mv ${path_figs}/s2a_DWI_preprocessing/screenshot0000.png ${path_figs}/s2a_DWI_preprocessing/${subject}_dwi_b0_preproc.png
	
# Extract a volume different than b0
mrconvert ${force} ./tmp/${subject}_dwi_den_gibbs_preproc_bias_reoriented.nii \
-coord 3 12 -axes 0,1,2 \
./tmp/${subject}_dwi_den_gibbs_preproc_bias_reoriented_13.nii.gz
	
# mrview
mrview ${force} -quiet \
-load ./tmp/${subject}_dwi_den_gibbs_preproc_bias_reoriented_b0.nii.gz \
-mode 2 \
-overlay.load ./tmp/${subject}_dwi_den_gibbs_preproc_bias_reoriented_13.nii.gz \
-overlay.opacity 0.4 \
-capture.folder ${path_figs}/s2a_DWI_preprocessing/ -capture.grab \
-exit
	
# Change the stander mrview-name of the file
mv ${path_figs}/s2a_DWI_preprocessing/screenshot0000.png ${path_figs}/s2a_DWI_preprocessing/${subject}_dwi_selfaligment_preproc.png	


fi


# T1_pprerocessing
if [ "${t1_preprocessing_flag}" == 1 ];then

# Create the folder
if [ ! -d "${path_figs}/s2a_T1_preprocessing/" ];then
	mkdir ${path_figs}/s2a_T1_preprocessing/
fi

# Create a temp folder to download the images
if [ ! -d "./tmp" ];then
	mkdir -p ./tmp
fi

# Open a SSH connection and download the images
sshpass -f ~/.cesvima_password \
scp t192950@magerit.cesvima.upm.es:/media/beegfs/home/t192/t192950/StructuralFC/data/DWI/${subject}/${subject}_3DT1_iso_reoriented.nii.gz \
./tmp/${subject}_3DT1_iso_reoriented.nii.gz
sshpass -f ~/.cesvima_password \
scp t192950@magerit.cesvima.upm.es:/media/beegfs/home/t192/t192950/StructuralFC/data/DWI/${subject}/segmentation/${subject}_3DT1_bet.nii.gz \
./tmp/${subject}_3DT1_bet.nii.gz
sshpass -f ~/.cesvima_password \
scp t192950@magerit.cesvima.upm.es:/media/beegfs/home/t192/t192950/StructuralFC/data/DWI/${subject}/registration/${subject}_AAL_T1space.nii.gz \
./tmp/${subject}_AAL_T1space.nii.gz

# Check brain extraction
# mrview
mrview ${force} -quiet \
-load ./tmp/${subject}_3DT1_iso_reoriented.nii.gz \
-mode 2 \
-overlay.load ./tmp/${subject}_3DT1_bet.nii.gz \
-overlay.opacity 0.4 \
-capture.folder ${path_figs}/s2a_T1_preprocessing/ -capture.grab \
-exit
		
# Change the stander mrview-name of the file
mv ${path_figs}/s2a_T1_preprocessing/screenshot0000.png ${path_figs}/s2a_T1_preprocessing/${subject}_T1_bet.png
	
# Check atlas 
mrview ${force} -quiet \
-load ./tmp/${subject}_3DT1_iso_reoriented.nii.gz \
-mode 2 \
-overlay.load ./tmp/${subject}_AAL_T1space.nii.gz \
-overlay.opacity 0.4 \
-capture.folder ${path_figs}/s2a_T1_preprocessing/ -capture.grab \
-exit
	
# Change the stander mrview-name of the file
mv ${path_figs}/s2a_T1_preprocessing/screenshot0000.png ${path_figs}/s2a_T1_preprocessing/${subject}_AAL_T1space.png	



fi

# Segmentation
if [ "${segmentation_flag}" == 1 ];then

# Create the folder
if [ ! -d "${path_figs}/s2b_segmentation/" ];then
	mkdir ${path_figs}/s2b_segmentation/
fi


# Create a temp folder to download the images
if [ ! -d "./tmp" ];then
	mkdir -p ./tmp
fi

# Open a SSH connection and download the images
sshpass -f ~/.cesvima_password \
scp t192950@magerit.cesvima.upm.es:/media/beegfs/home/t192/t192950/StructuralFC/data/DWI/${subject}/segmentation/${subject}_5TT.nii.gz \
./tmp/${subject}_5TT.nii.gz
sshpass -f ~/.cesvima_password \
scp t192950@magerit.cesvima.upm.es:/media/beegfs/home/t192/t192950/StructuralFC/data/DWI/${subject}/segmentation/${subject}_3DT1_bet.nii.gz \
./tmp/${subject}_3DT1_bet.nii.gz

# Extract gray and white matter
mrconvert ${force} ./tmp/${subject}_5TT.nii.gz -coord 3 3 -axes 0,1,2 ./tmp/${subject}_gmwm.nii.gz

# Check gm-wm boundary
mrview ${force} -quiet -nthreads ${cores} \
-load ./tmp/${subject}_3DT1_bet.nii.gz \
-mode 2 \
-overlay.load ./tmp/${subject}_gmwm.nii.gz \
-overlay.opacity 0.4 \
-overlay.colourmap 1 \
-capture.folder ${path_figs}/s2b_segmentation/ -capture.grab \
-exit
		
# Change the stander mrview-name of the file
mv ${path_figs}/s2b_segmentation/screenshot0000.png ${path_figs}/s2b_segmentation/${subject}_5tt.png


fi

# Registration
if [ "${registration_flag}" == 1 ];then

# Create the folder
if [ ! -d "${path_figs}/s2c_registration/" ];then
	mkdir ${path_figs}/s2c_registration/
fi

# Create a temp folder to download the images
if [ ! -d "./tmp" ];then
	mkdir -p ./tmp
fi

# Open a SSH connection and download the images
sshpass -f ~/.cesvima_password \
scp t192950@magerit.cesvima.upm.es:/media/beegfs/home/t192/t192950/StructuralFC/data/DWI/${subject}/registration/${subject}_AAL_b0space_dilated.nii.gz \
./tmp/${subject}_AAL_b0space_dilated.nii.gz
sshpass -f ~/.cesvima_password \
scp t192950@magerit.cesvima.upm.es:/media/beegfs/home/t192/t192950/StructuralFC/data/DWI/${subject}/registration/${subject}_5TT_gmwmi_b0space.nii.gz \
./tmp/${subject}_5TT_gmwmi_b0space.nii.gz

# Extract the preprocessed b0
if  [ ! -f "./tmp/${subject}_dwi_den_gibbs_preproc_bias_reoriented.nii" ];then
sshpass -f ~/.cesvima_password \
scp t192950@magerit.cesvima.upm.es:/media/beegfs/home/t192/t192950/StructuralFC/data/DWI/${subject}/preprocess/${subject}_dwi_den_gibbs_preproc_bias_reoriented.nii \
./tmp/${subject}_dwi_den_gibbs_preproc_bias_reoriented.nii

mrconvert ${force} ./tmp/${subject}_dwi_den_gibbs_preproc_bias_reoriented.nii \
-coord 3 0 -axes 0,1,2 \
./tmp/${subject}_dwi_den_gibbs_preproc_bias_reoriented_b0.nii.gz
fi

# Check AAL in b0 space
mrview ${force} -quiet -nthreads ${cores} \
-load ./tmp/${subject}_dwi_den_gibbs_preproc_bias_reoriented_b0.nii.gz \
-mode 2 \
-overlay.load ./tmp/${subject}_AAL_b0space_dilated.nii.gz \
-overlay.opacity 0.4 \
-capture.folder ${path_figs}/s2c_registration -capture.grab \
-exit

# Change the stander mrview-name of the file
mv ${path_figs}/s2c_registration/screenshot0000.png ${path_figs}/s2c_registration/${subject}_AAL_b0space.png

# Check gmwmi in b0 space
mrview ${force} -quiet -nthreads ${cores} \
-load ./tmp/${subject}_dwi_den_gibbs_preproc_bias_reoriented_b0.nii.gz \
-mode 2 \
-overlay.load ./tmp/${subject}_5TT_gmwmi_b0space.nii.gz \
-overlay.opacity 0.4 \
-capture.folder ${path_figs}/s2c_registration -capture.grab \
-exit
		
# Change the stander mrview-name of the file
mv ${path_figs}/s2c_registration/screenshot0000.png ${path_figs}/s2c_registration/${subject}_5TT_gmwmi_b0space.png
	

fi


# Registration
if [ "${tractography_flag}" == 1 ];then

# Create the folder
if [ ! -d "${path_figs}/s2e_tractography/" ];then
	mkdir ${path_figs}/s2e_tractography/
fi

# Create a temp folder to download the images
if [ ! -d "./tmp" ];then
	mkdir -p ./tmp
fi

# Open a SSH connection and download the images
sshpass -f ~/.cesvima_password \
scp t192950@magerit.cesvima.upm.es:/media/beegfs/home/t192/t192950/StructuralFC/data/DWI/${subject}/structural_measures/${subject}_10k_seed_dynamic.tck \
./tmp/${subject}_10k_seed_dynamic.tck

# Extract the preprocessed b0
if  [ ! -f "./tmp/${subject}_dwi_den_gibbs_preproc_bias_reoriented.nii" ];then
sshpass -f ~/.cesvima_password \
scp t192950@magerit.cesvima.upm.es:/media/beegfs/home/t192/t192950/StructuralFC/data/DWI/${subject}/preprocess/${subject}_dwi_den_gibbs_preproc_bias_reoriented.nii \
./tmp/${subject}_dwi_den_gibbs_preproc_bias_reoriented.nii
fi

mrconvert ${force} ./tmp/${subject}_dwi_den_gibbs_preproc_bias_reoriented.nii \
-coord 3 0 -axes 0,1,2 \
./tmp/${subject}_dwi_den_gibbs_preproc_bias_reoriented_b0.nii.gz


# Check AAL in b0 space
mrview ${force} -quiet -nthreads ${cores} \
-load ./tmp/${subject}_dwi_den_gibbs_preproc_bias_reoriented_b0.nii.gz \
-mode 2 \
-tractography.load ./tmp/${subject}_10k_seed_dynamic.tck \
-capture.folder ${path_figs}/s2e_tractography -capture.grab \
-exit

# Change the stander mrview-name of the file
mv ${path_figs}/s2e_tractography/screenshot0000.png ${path_figs}/s2e_tractography/${subject}_10k_seed_dynamic.png
	

fi


done < ${filename}

# Remove the temporal files used.
if [ -d "./tmp/" ];then
	rm -R ./tmp/
fi


# Open a SSH connection and upload the images to the supercomputer
sshpass -f ~/.cesvima_password \
ssh t192950@magerit.cesvima.upm.es "mkdir -p /media/beegfs/home/t192/t192950/StructuralFC/figs/check/"
sshpass -f ~/.cesvima_password \
scp -r ${path_figs}/ t192950@magerit.cesvima.upm.es:/media/beegfs/home/t192/t192950/StructuralFC/figs/







