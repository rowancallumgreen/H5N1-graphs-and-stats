library(magrittr)
library(dplyr)
library(stringr)
library(readr)
library(data.table)
library(tidyr)
data.table::fread("/scratch/st-aleeks02-1/Rowan/H5LinkageFolder/file.csv")->recombdata

head(recombdata)

recombdata%<>%mutate(RevCount=str_count(Library,"RevStrand"),
                      Start=str_split_i(V2,"_",1),
                      End=str_split_i(V2,"_",3))
recombdata%<>%mutate(Library2=gsub("_RevStrand","",Library))

recombdata$Start[recombdata$RevCount==2]->Ends_rev
recombdata$End[recombdata$RevCount==2]->Starts_rev
recombdata$Start[recombdata$RevCount==2]<-Starts_rev
recombdata$End[recombdata$RevCount==2]<-Ends_rev
recombdata%<>%mutate(RecombEvent=paste(Start,End,
                                      str_split_i(Library,"_",2),
                                      str_split_i(Library,"_",3),
                                      sep="_"))
recombdata%<>%mutate(Sample=str_split_i(Library,"_",2))

#Labelling up all recombination events as deletion, duplication, copyback or multisegment
recombdata$Type<-NA
recombdata$End%<>%as.numeric()
recombdata$Start%<>%as.numeric()
recombdata$Type[recombdata$End>recombdata$Start]<-"Del"
recombdata$Type[recombdata$End<recombdata$Start]<-"Dup"
recombdata$Type[recombdata$RevCount==1]<-"Cpb"
recombdata$Type[str_split_i(recombdata$Library2,"_",3)!=str_split_i(recombdata$Library2,"_",12)]<-"Multi-Segment"

recombdata%>%dplyr::group_by(Start,End,Type,Sample,RecombEvent,str_split_i(Library2,"_",3))%>%tally()%>%dplyr::rename("Segment"=`str_split_i(Library2, "_", 3)`)->PerSampleTypeSegment
PerSampleTypeSegment$Segment[is.na(PerSampleTypeSegment$Segment)]<-"NA"

read_delim("/scratch/st-aleeks02-1/Rowan/H5LinkageFolder/FluDVG_Dataset_Report_22Sept25_HostGroups.tsv",guess_max=10000)->report
report%>%dplyr::select(Run,starts_with("ReadCounts:"))->ReadCounts
ReadCounts%<>%pivot_longer(cols=starts_with("ReadCounts:"),names_to="Segment",values_to="AlignedReads")
ReadCounts$Segment%<>%gsub("ReadCounts:","",.)

#Merging per segment per sample read counts onto the table of event reads of support counts
merge(ReadCounts%>%dplyr::rename("Sample"="Run"),PerSampleTypeSegment,by=c("Segment","Sample"))->subplot1
subplot1%<>%mutate(Jfreq=n/AlignedReads)
subplot1$Segment[subplot1$Type=="Multi-Segment"]<-"Mixed"

subplot1%>%dplyr::group_by(Sample)%>%
  filter(Jfreq == max(Jfreq, na.rm=TRUE))->HighestJfreq

subplot1%>%subset(Type=="Del")%>%dplyr::group_by(Sample)%>%
  filter(Jfreq == max(Jfreq, na.rm=TRUE))->HighestJfreqDel

write_csv(HighestJfreq,"/scratch/st-aleeks02-1/Rowan/H5LinkageFolder/HighestJfreq.csv")
write_csv(HighestJfreqDel,"/scratch/st-aleeks02-1/Rowan/H5LinkageFolder/HighestJfreqDel.csv")
