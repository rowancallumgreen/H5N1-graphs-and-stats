Start<-1
End<-10
Start->StartOG
#10844 unique SRRs

#Making starts and ends
# seq(1,10844,by=50)->Starts
# seq(50,10844,by=50)->Ends
# c(Ends,10844)->Ends
# write.table(Starts,
#             "/scratch/st-aleeks02-1/Rowan/H5LinkageFolder/DVGness_MP/StartIndex.txt",
#             col.names=F,row.names=F,quote=F)
# write.table(Ends,
#             "/scratch/st-aleeks02-1/Rowan/H5LinkageFolder/DVGness_MP/EndIndex.txt",
#             col.names=F,row.names=F,quote=F)

#N deleted to be run on parallel
library(magrittr)
library(dplyr)
library(stringr)
library(readr)
library(tidyr)
library(slider)

# list.files("/home/rgreen06/Deletions_Duplications", pattern="*_Deletions.csv", full.names=TRUE,recursive=T)->AllDels
# read_csv(AllDels[1])->Seg1
# Seg1$Segment<-str_split_i(str_split_i(AllDels[1],"_",1),"/",5)
# for(i in 2:length(AllDels)){
#   read_csv(AllDels[i])->temp
#   temp$Segment<-str_split_i(str_split_i(AllDels[i],"_",1),"/",5)
#   rbind(Seg1,temp)->Seg1
# }
# 
# read_delim("/home/rgreen06/FluDVG_Dataset_Report_22Sept25.tsv",guess_max=10000)->report
# report%>%dplyr::select(Run,starts_with("ReadCounts:"))->ReadCounts
# ReadCounts%<>%pivot_longer(cols=starts_with("ReadCounts:"),names_to="Segment",values_to="AlignedReads")
# ReadCounts$Segment%<>%gsub("ReadCounts:","",.)
# ReadCounts%>%dplyr::rename("SRR"="Run")%>%merge(Seg1,by=c("Segment","SRR"))->DVGs

#write_csv(DVGs,"/scratch/st-aleeks02-1/Rowan/H5LinkageFolder/DVGness_MP/AllDVGs.csv")
read_csv("/scratch/st-aleeks02-1/Rowan/H5LinkageFolder/DVGness_MP/AllDVGs.csv")->DVGs

DVGs%<>%subset(SRR%in%unique(DVGs$SRR)[Start:End])

DVGs$Segment[is.na(DVGs$Segment)]<-"NA"

DVGs%>%dplyr::group_by(Segment)%>%
  dplyr::summarise(minstart=min(minStart),
                   maxend=max(minEnd))->searchzone #Define area of each segment which has at times been deleted

DVGs$SRR%>%unique()->SRRs#List of each sample, each will need its own DVGness 
DVGs%>%subset(SRR==SRRs[1])->tempsub #Running 1 to start with and then binding the rest on
df <- data.frame(Segment=numeric(),#Empty dataframe for output
                 position=numeric()) 
for(i in 1:nrow(searchzone)){#For each segment
  cbind(rep(searchzone$Segment[i],#make a table of each position to be searched for deletions in each segment
            length(searchzone$minstart[i]:searchzone$maxend[i])),
        searchzone$minstart[i]:searchzone$maxend[i])->t
  names(t)<-c("Segment","position")
  rbind(df ,t)->df
}
names(df)<-c("Segment","position")#names didnt work there
df$position%<>%as.numeric()
df->dfFill
dfFill$readsDeleted<-NA#Set empty column for # reads deleted
for(i in 1:nrow(dfFill)){
  dfFill$Segment[i]->Seg
  dfFill$position[i]->Pos
  tempsub%>%subset(Segment==Seg)%>%#For each position subset the bedfile of the wanted sample for only deletions with start< and end> than chosen position
                     subset(minStart<Pos)%>%
                     subset(minEnd>Pos)->d
  if(nrow(d)<1){0->dfFill$readsDeleted[i]}#If no rows in this then there is 0 deletion coverage at that position
  else{sum(d$x)->dfFill$readsDeleted[i]}#else get the sum of the readcounts for every dvg mapping across that position and record that
}

dfFill$SRR<-SRRs[1]#Name the SRA column

for(j in 2:length(SRRs)){#Do that for all samples
  SRRs[j]->ChosenSRR
  DVGs%>%subset(SRR==ChosenSRR)->tempsub
  df->dfFillx
  dfFillx$readsDeleted<-NA
  for(i in 1:nrow(dfFillx)){
    dfFillx$Segment[i]->Seg
    dfFillx$position[i]->Pos
    tempsub%>%subset(Segment==Seg)%>%#For each position subset the bedfile of the wanted sample for only deletions with start< and end> than chosen position
      subset(minStart<Pos)%>%
      subset(minEnd>Pos)->d
    if(nrow(d)<1){0->dfFillx$readsDeleted[i]}
    else{sum(d$x)->dfFillx$readsDeleted[i]}
  }
  dfFillx$SRR<-SRRs[j]
  rbind(dfFill,dfFillx)->dfFill
  print(j)
}

dfFill%>%
  dplyr::ungroup()%>%
  dplyr::group_by(Segment,SRR)%>%
  dplyr::reframe(
    rollmean=slide_dbl(.x = readsDeleted, .f = mean, .before = (249), .complete = TRUE)
  )%>%
  dplyr::group_by(Segment,SRR)%>%
  dplyr::summarise(
    Mean_Del_250=max(rollmean,na.rm=T))->DVGness_tablex




write_csv(dfFill,paste0("/scratch/st-aleeks02-1/Rowan/H5LinkageFolder/DVGness_MP/Ndeleted_",Start,"_",End,"_Batch.csv"))
write_csv(DVGness_tablex,paste0("/scratch/st-aleeks02-1/Rowan/H5LinkageFolder/DVGness_MP/Avg_Ndeleted_",Start,"_",End,"_Batch.csv"))

