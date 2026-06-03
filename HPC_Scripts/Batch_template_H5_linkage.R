Start<-1
End<-10
Start->StartOG

#Linkage to be run on parallel
library(magrittr)
library(dplyr)
library(stringr)
library(readr)
file_list_txt <- list.files(path=
                              "/scratch/st-aleeks02-1/Rowan/00_manuscript_H5N1/IntraBED_ReadEntry_3Nov25",
                            pattern = "\\.txt$", full.names = TRUE)
length(file_list_txt)->fileN
str_split_i(file_list_txt,"/",7)->file_list_txt2
str_split_i(file_list_txt2,"_",1)%>%unique()->file_list_txt_samples

#First sample base
file_achieved<-NA
while (is.na(file_achieved)) {
  file_path <- file_list_txt[Start]
  read_csv(file_path,col_names = F,show_col_types = F)->FirstSample
  if(nrow(FirstSample)>0){"Done"->file_achieved}
  else{Start<-Start+1}
}


  FirstSample$X1->FirstSample
  which(startsWith(FirstSample, "SRR"))->ReadRows
  #diff(ReadRows)%>%hist()
  
  list()->RecombinationLibraries
  which(grepl("@NewLibrary",FirstSample))->NewLibStarts
  c(NewLibStarts,length(FirstSample)+1)->NewLibStarts
  #diff(NewLibStarts)%>%hist()
  for(i in 1:(length(NewLibStarts)-1)){
    FirstSample[NewLibStarts[i]:(NewLibStarts[i+1]-1)]->RecombinationLibraries[[i]]
  }
  
  #Do for lib 1 and then bind on each other lib in a loop
  RecombinationLibraries[[1]]->LibraryX
  LibName<-gsub("@NewLibrary: ","",LibraryX[1])
  which(startsWith(LibraryX,"SRR"))->ReadsLines
  #Make the first event then loop for futher events
  LibraryX[ReadsLines[1]]->Reads
  Reads%<>%str_split_1("\t")
  if(length(which(Reads==""))>0){Reads[-which(Reads=="")]->Reads}
  
  Reads%<>%str_split_i("_",1)
  cbind(Reads,rep(LibraryX[(ReadsLines[1]-1)],length(Reads)))%>%as.data.frame()->Recombination_Data
  
  if(length(ReadsLines)>1){
    for(j in 2:length(ReadsLines)){
      LibraryX[ReadsLines[j]]->Reads
      Reads%<>%str_split_1("\t")
      if(length(which(Reads==""))>0){Reads[-which(Reads=="")]->Reads}
      Reads%<>%str_split_i("_",1)
      cbind(Reads,rep(LibraryX[(ReadsLines[j]-1)],length(Reads)))%>%as.data.frame()->Add
      Recombination_Data%<>%rbind(Add)
    }
  }
  
  Recombination_Data$Library<-LibName
  
  
  #Binding on other libs
  if(length(RecombinationLibraries)>1){
    for(i in 2:length(RecombinationLibraries)){
      #Do for lib 1 and then bind on each other lib in a loop
      RecombinationLibraries[[i]]->LibraryX
      LibName<-gsub("@NewLibrary: ","",LibraryX[1])
      which(startsWith(LibraryX,"SRR"))->ReadsLines
      #Make the first event then loop for futher events
      LibraryX[ReadsLines[1]]->Reads
      Reads%<>%str_split_1("\t")
      if(length(which(Reads==""))>0){Reads[-which(Reads=="")]->Reads}
      Reads%<>%str_split_i("_",1)
      cbind(Reads,rep(LibraryX[(ReadsLines[1]-1)],length(Reads)))%>%as.data.frame()->Recombination_Datax
      
      if(length(ReadsLines)>1){
        for(j in 2:length(ReadsLines)){
          LibraryX[ReadsLines[j]]->Reads
          Reads%<>%str_split_1("\t")
          if(length(which(Reads==""))>0){Reads[-which(Reads=="")]->Reads}
          Reads%<>%str_split_i("_",1)
          cbind(Reads,rep(LibraryX[(ReadsLines[j]-1)],length(Reads)))%>%as.data.frame()->Add
          Recombination_Datax%<>%rbind(Add)
        }
      }
      
      Recombination_Datax$Library<-LibName
      
      Recombination_Data%<>%rbind(Recombination_Datax)
    }
  }
  Recombination_Data$ReadFile<-str_split_i(str_split_i(file_path,"/",7),"\\.",1)
  Recombination_Data->Recombination_Data_Compiled

  #Main loop
for(for_i in (Start+1):End){
          
          file_path <- file_list_txt[for_i]
          
          read_csv(file_path,col_names = F,show_col_types = F)->FirstSample
          if(nrow(FirstSample)!=0){
            FirstSample$X1->FirstSample
            which(startsWith(FirstSample, "SRR"))->ReadRows
            #diff(ReadRows)%>%hist()
            
            list()->RecombinationLibraries
            which(grepl("@NewLibrary",FirstSample))->NewLibStarts
            c(NewLibStarts,length(FirstSample)+1)->NewLibStarts
            #diff(NewLibStarts)%>%hist()
            for(i in 1:(length(NewLibStarts)-1)){
              FirstSample[NewLibStarts[i]:(NewLibStarts[i+1]-1)]->RecombinationLibraries[[i]]
            }
            
            #Do for lib 1 and then bind on each other lib in a loop
            RecombinationLibraries[[1]]->LibraryX
            LibName<-gsub("@NewLibrary: ","",LibraryX[1])
            which(startsWith(LibraryX,"SRR"))->ReadsLines
            #Make the first event then loop for futher events
            LibraryX[ReadsLines[1]]->Reads
            Reads%<>%str_split_1("\t")
            if(length(which(Reads==""))>0){Reads[-which(Reads=="")]->Reads}
            
            Reads%<>%str_split_i("_",1)
            cbind(Reads,rep(LibraryX[(ReadsLines[1]-1)],length(Reads)))%>%as.data.frame()->Recombination_Data
            
            if(length(ReadsLines)>1){
              for(j in 2:length(ReadsLines)){
                LibraryX[ReadsLines[j]]->Reads
                Reads%<>%str_split_1("\t")
                if(length(which(Reads==""))>0){Reads[-which(Reads=="")]->Reads}
                Reads%<>%str_split_i("_",1)
                cbind(Reads,rep(LibraryX[(ReadsLines[j]-1)],length(Reads)))%>%as.data.frame()->Add
                Recombination_Data%<>%rbind(Add)
              }
            }
            
            Recombination_Data$Library<-LibName
            
            
            #Binding on other libs
            if(length(RecombinationLibraries)>1){
              for(i in 2:length(RecombinationLibraries)){
                #Do for lib 1 and then bind on each other lib in a loop
                RecombinationLibraries[[i]]->LibraryX
                LibName<-gsub("@NewLibrary: ","",LibraryX[1])
                which(startsWith(LibraryX,"SRR"))->ReadsLines
                #Make the first event then loop for futher events
                LibraryX[ReadsLines[1]]->Reads
                Reads%<>%str_split_1("\t")
                if(length(which(Reads==""))>0){Reads[-which(Reads=="")]->Reads}
                Reads%<>%str_split_i("_",1)
                cbind(Reads,rep(LibraryX[(ReadsLines[1]-1)],length(Reads)))%>%as.data.frame()->Recombination_Datax
                
                if(length(ReadsLines)>1){
                  for(j in 2:length(ReadsLines)){
                    LibraryX[ReadsLines[j]]->Reads
                    Reads%<>%str_split_1("\t")
                    if(length(which(Reads==""))>0){Reads[-which(Reads=="")]->Reads}
                    Reads%<>%str_split_i("_",1)
                    cbind(Reads,rep(LibraryX[(ReadsLines[j]-1)],length(Reads)))%>%as.data.frame()->Add
                    Recombination_Datax%<>%rbind(Add)
                  }
                }
                
                Recombination_Datax$Library<-LibName
                
                Recombination_Data%<>%rbind(Recombination_Datax)
              }
            }
            Recombination_Data$ReadFile<-str_split_i(str_split_i(file_path,"/",7),"\\.",1)
            rbind(Recombination_Data,Recombination_Data_Compiled)->Recombination_Data_Compiled
            
          }
}
  
write_csv(Recombination_Data_Compiled,paste0("H5N1_read_data_",StartOG,"_",End,"_Batch.csv"))

#I think we want to run ~200 jobs, 
#we have 22184 files and 10500 are done
#This would have every job doing ~60 files
# seq(10501,22184,by=60)->starts
# seq(10560,22184,by=60)->ends
# c(ends,22184)->ends
# write.table(starts,
#             "H5_batch_starts.txt",
#             col.names=F,row.names=F,quote=F)
# write.table(ends,
#             "H5_batch_ends.txt",
#             col.names=F,row.names=F,quote=F)


