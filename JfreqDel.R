#Read in the highest Jfreq DVG per sample
read_csv("Jfreq/HighestJfreqDel.csv",na="")->HighestJfreqDel

#The same N should lead to a higher Jfreq in shorter segments if coverage were equal HOWEVER as smaller segments have higher coverage the same N actually leads to lower Jfreq among the most common DVGs 
HighestJfreqDel%>%ggplot(aes(n,Jfreq))+geom_smooth(method="lm",aes(col=Segment))+scale_x_log10()+scale_y_log10()
HighestJfreqDel%>%dplyr::group_by(Sample)%>%tally()%>%subset(n>1)->MultiMaxDVGSample

HighestJfreqDel%>%subset(!Sample%in%MultiMaxDVGSample$Sample)%>%
  dplyr::rename("Nreads_DVGOfHighestJfreq"=n,Run=Sample,
                SegmentOfHighestJfreq=Segment)%>%
  merge(report4_over30,by="Run")->PolMod.df.2

#Does the 80-1203 NP del appear in any other hostthan cattle?
PolMod.df.2%>%subset(Start==80&End==1203&SegmentOfHighestJfreq=="NP")%>%
  dplyr::group_by(HostGroup)%>%
  tally()

#How often does the highest Jfreq seg = the highest DVGness seg?
#If more common that by chance then not only does highest generation but also higher selective success drive highest DVGness segment
table(PolMod.df.2$SegmentOfHighestJfreq==PolMod.df.2$MostDefectiveSegment_locSelf)
#In 58% of cases the segment with highest DVGness = the segment with highest Jfreq DVG

#Looking for that super common NP DelVG, is it the same breakpoints in D1.1 & B3.13?
# PolMod.df.2%>%
#   subset(HostGroup=="Hoofed Ruminants (Bovidae)")->Bovidae_NP2
# 
# Bovidae_NP2%>%
#   dplyr::group_by(Start,End,SegmentOfHighestJfreq,VirusGenotype)%>%
#   tally()%>%
#   arrange(desc(n))%>%
#   head(n=30)%>%
#   dplyr::ungroup()%>%
#   mutate(DelVG=paste(SegmentOfHighestJfreq,Start,End))%>%
#   mutate(DelVG=as.factor(DelVG))%>%
#   mutate(DelVG=fct_reorder(DelVG,n))->topDelBov
# 
# ggplot(topDelBov,
#        aes(n,DelVG))+
#   geom_col(aes(fill=VirusGenotype))
# 
# #Repeat just for segments
# Bovidae_NP2%>%
#   dplyr::group_by(SegmentOfHighestJfreq,VirusGenotype)%>%
#   tally()%>%
#   arrange(desc(n))%>%
#   head(n=16)%>%
#   dplyr::ungroup()%>%
#   mutate(Segment=as.factor(SegmentOfHighestJfreq))%>%
#   mutate(Segment=fct_reorder(Segment,n))->topSegBov
# 
# ggplot(topSegBov,
#        aes(n,Segment))+
#   geom_col(aes(fill=VirusGenotype))
# 
# Bovidae_NP2%>%
#   mutate(NP_80_1203=grepl("80_1203_",RecombEvent)&
#            SegmentOfHighestJfreq=="NP")%>%
#   dplyr::group_by(NP_80_1203,VirusGenotype)%>%
#   tally()
#D1.1 actually has this specific deletion a higher percent of the time than B3.13 as the most abundant by Jfreq (30% vs 22%)

#Does this NP thing continue into the other genotypes of bovidae
# HighestJfreqDel%>%subset(!Sample%in%MultiMaxDVGSample$Sample)%>%
#   dplyr::rename("Nreads_DVGOfHighestJfreq"=n,Run=Sample,
#                 SegmentOfHighestJfreq=Segment)%>%
#   merge(report3,by="Run")%>%
#   subset(HostGroup=="Hoofed Ruminants (Bovidae)")->PolMod.df.3
#It is seen once for B3.6 but we dont really have much data for that or any other genotypes
#Basically, any genotype in which we have cow samples, it is seen
#Can we align the break point for these 3 genotypes?




#Do those which match have higher DVGness -- slightly

PolMod.df.2%<>%mutate(MatchingSegs=SegmentOfHighestJfreq==MostDefectiveSegment_locSelf,
                      DVGness=DVG_abundance/100)

ggplot(PolMod.df.2,aes(DVGness*100))+
  geom_density(position='identity',alpha=0.5,aes(fill=MatchingSegs,col=MatchingSegs))

#Picking a segment based on the DVGness ratio among all segments and seeing how often this matched the highest Jfreq DVG species
#1. For every sample get the DVGness in each segment to sum to 1
#2. Pick a segment based on probabilities -- sample(prob=x)
#3. Test if it matches the segment of highest JFreq DVG species
PolMod.df.2%>%dplyr::select(starts_with("DVGness_locSelf"))->DVGness_by_seg
rowSums(DVGness_by_seg)->DVGness_by_seg.rowsums
for(i in 1:nrow(DVGness_by_seg)){
  DVGness_by_seg[i,]/DVGness_by_seg.rowsums[i]->DVGness_by_seg[i,]
}
table(rowSums(DVGness_by_seg))#all converted to sum to 1
c()->MatchingSegs
DVGness_by_seg[-(which(DVGness_by_seg.rowsums==0)),]->DVGness_by_seg
names(DVGness_by_seg)%>%str_split_i("_",3)->SegmentsOrdered

for(i in 1:100){
  DVGness_by_seg%>%
    as_tibble()%>%
    rowwise()%>%
    dplyr::mutate(SegmentMatch=which(names(DVGness_by_seg)==sample(x=names(DVGness_by_seg),size=1,prob=c_across(everything()))))->temp
  temp%<>%mutate(SegmentExpectedHighestJFreq=SegmentsOrdered[SegmentMatch])
  
  table(temp$SegmentExpectedHighestJFreq==PolMod.df.2$SegmentOfHighestJfreq[-(which(DVGness_by_seg.rowsums==0))])%>%as.data.frame()->table.temp
  if(i == 1){table.temp->NullDistribution
  }else{
    rbind(NullDistribution,table.temp)->NullDistribution}
}
NullDistribution$Rep<-rep(1:100,each=2)
NullDistribution%>%pivot_wider(names_from=Var1,values_from=Freq)%>%mutate(propMatch=`TRUE`/(`TRUE`+`FALSE`))->NullDistribution.wide
quantile(NullDistribution.wide$propMatch,c(0.025,0.975))
