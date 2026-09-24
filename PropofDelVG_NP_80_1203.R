"/scratch/st-aleeks02-1/Rowan/QuartoTesting/AllDVGs_10k.csv"->RecombLocation
"/scratch/st-aleeks02-1/Rowan/H5LinkageFolder/FluDVG_Dataset_Report_22Sept25_HostGroups.tsv"->ReportLocation
"/scratch/st-aleeks02-1/Rowan/H5LinkageFolder/100_depth_SRAs.txt"->filt_100_depth_SRAs
getwd()->WD
if(grepl('/Users',WD)){
  setwd("/Users/rgreen06/Documents/GitHub/H5N1-graphs-and-stats")
  "AllDVGs_10k.csv"->RecombLocation
  "FluDVG_Dataset_Report_22Sept25_HostGroups.tsv"->ReportLocation
  "100_depth_SRAs.txt"->filt_100_depth_SRAs
}
library(plyr)
library(dplyr)
library(stringr)
library(tidyr)
library(readr)
library(ggplot2)

read.table(filt_100_depth_SRAs,
           col.names="SRR")->filt_100_depth_SRAs

read_csv("/Users/rgreen06/Downloads/NP_Deletions.csv")->subplot1

subplot1%<>%subset(SRR%in%filt_100_depth_SRAs$SRR&x>4)
read_delim(ReportLocation)%>%
  subset(!is.na(HostGroup))%>%
  dplyr::select(Run,HostGroup,`ReadCounts:NP`)%>%
  merge(subplot1,by.x="Run",by.y="SRR")%>%
  mutate(Jfreq=x/`ReadCounts:NP`)%>%
  dplyr::group_by(HostGroup=="Hoofed Ruminants (Bovidae)",
                  DVG_ID)%>%
  dplyr::summarise(TotalJfreq=sum(Jfreq))%>%
  arrange(desc(TotalJfreq))%>%
  dplyr::ungroup()%>%
  dplyr::group_by(`HostGroup == "Hoofed Ruminants (Bovidae)"`)%>%
  dplyr::mutate(SumJfreqHost=sum(TotalJfreq))%>%
  dplyr::ungroup()%>%
  mutate(propJfreq=TotalJfreq/SumJfreqHost)->NPDelVGs

NPDelVGs$ID<-NPDelVGs$DVG_ID
NPDelVGs$ID[!NPDelVGs$DVG_ID%in%c("70-77^1214-1222:1143",
                                  "75-85^1198-1209:1122")]<-"Other"

NPDelVGs$ID<-factor(NPDelVGs$ID,levels=c("75-85^1198-1209:1122",
                                         "70-77^1214-1222:1143","Other"))
NPDelVGs%>%
  arrange(desc(propJfreq))%>%
  dplyr::mutate(order = row_number()) %>%
  ggplot(aes(`HostGroup == "Hoofed Ruminants (Bovidae)"`,propJfreq,group = order))+
  geom_col(col="black",aes(fill=ID),position='stack')+
  scale_fill_manual(values=c('red','blue','grey'))+
  scale_x_discrete(labels=c("Other","Bovidae"),name="Host Group")+
  scale_colour_discrete(name="DVG ID")+
  ggtitle("NP DelVGs across all samples")+
  ylab("Proportion of Normalised NP DelVG Abundance")->NPplot

NPDelVGs%>%
  arrange(desc(propJfreq))%>%
  dplyr::mutate(order = row_number()) %>%
  ggplot(aes(`HostGroup == "Hoofed Ruminants (Bovidae)"`,TotalJfreq,group = order))+
  geom_col(col="black",aes(fill=ID),position='stack')+
  scale_fill_manual(values=c('red','blue','grey'))+
  scale_x_discrete(labels=c("Other","Bovidae"),name="Host Group")+
  scale_colour_discrete(name="DVG ID")+
  ggtitle("NP DelVGs across all samples")+
  ylab("Normalised NP DelVG Abundance")->NPplot2

subplot1%>%subset(DVG_ID==NPDelVGs$DVG_ID[1])->Samples_80
subplot1%>%subset(DVG_ID==NPDelVGs$DVG_ID[2])->Samples_73
table(Samples_80$SRR%in%Samples_73$SRR)
table(Samples_73$SRR%in%Samples_80$SRR)


