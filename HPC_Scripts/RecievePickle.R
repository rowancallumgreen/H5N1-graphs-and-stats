library(tidyverse)
library(magrittr)
library(PNWColors)
library(Matrix)

theme_set(theme_bw(base_family="mono"))
options(ggplot2.discrete.colour= list(c("red", "blue"), 
                                      c(pnw_palette("Sunset",7),pnw_palette("Sailboat",6),
                                        pnw_palette("Lake",8)[-(1:2)]),
                                      colors()))
read_csv('rowsums_pb2.txt',col_names = F)->DVGtotalReadCounts

rows <- as.integer(readLines("rows_pb2.txt"))
cols <- as.integer(readLines("cols_pb2.txt"))
data_values <- as.numeric(readLines("data_pb2.txt"))

# Adjust indices for R (1-based) if necessary
# SciPy COO matrix uses 0-based indexing, R sparse matrices use 1-based.
rows_R <- rows + 1
cols_R <- cols + 1

# Create the sparse matrix
# The 'dims' argument specifies the dimensions of the full (dense) matrix
sparse_matrix_R <- sparseMatrix(i = rows_R, j = cols_R, x = data_values,
                                dims = c(max(rows_R), max(cols_R)))

summary(sparse_matrix_R)->pb2R

read_csv('colnames_pb2.txt',col_names=F)->colnamespb2
#pb2R%<>%subset(x>2)
names(colnamespb2)<-"SRR"
colnamespb2$j<-1:nrow(colnamespb2)
pb2R%<>%merge(colnamespb2,by="j")
pb2R%>%dplyr::group_by(j)%>%tally()->DVGperSample
DVGperSample$n%>%hist(main="DVG per Sample")
read_csv('rownames_pb2.txt',col_names=F)->rownamespb2
names(rownamespb2)<-"DVG_ID"
rownamespb2$i<-1:nrow(rownamespb2)
pb2R%<>%merge(rownamespb2,by="i")
pb2R%>%dplyr::group_by(i)%>%tally()->SampleperDVG
SampleperDVG$n%>%hist(main="Sample per DVG")

rownamespb2[1:30,]

pb2R%<>%mutate(minStart=str_split_i(DVG_ID,"-",1))
pb2R%<>%mutate(minEnd=str_split_i(str_split_i(DVG_ID,"\\^",2),"-",1))
pb2R$minStart%<>%as.numeric()
pb2R$minEnd%<>%as.numeric()#476163 (~10,000 duplications) across #8150 samples
pb2R$SRR%>%unique()->OriginalSRRs
pb2R%<>%mutate(length=as.numeric(str_split_i(DVG_ID,":",2)))
pb2R%>%subset(length<1)->Ins#Insertions
pb2R%<>%subset(length>0)
pb2R$SRR%>%unique()->DeletionSRRs
length(OriginalSRRs[!OriginalSRRs%in%DeletionSRRs])
#146 samples lost because only have duplications

Ins%>%head()
write_csv(Ins,"Deletions_Duplications/PB2_Duplications.csv")
write_csv(pb2R,"Deletions_Duplications/PB2_Deletions.csv")
segments<-c("pb2","pb1","pa","ha","na","ns","mp","np")
for(SEG in segments[-1]){
  read_csv(paste0('rowsums_',SEG,'.txt'),col_names = F)->DVGtotalReadCounts
  
  rows <- as.integer(readLines(paste0('rows_',SEG,'.txt')))
  cols <- as.integer(readLines(paste0('cols_',SEG,'.txt')))
  data_values <- as.numeric(readLines(paste0('data_',SEG,'.txt')))
  
  # Adjust indices for R (1-based vs 0-based) 
  rows_R <- rows + 1
  cols_R <- cols + 1
  
  # Create the sparse matrix
  # The 'dims' argument specifies the dimensions of the full (dense) matrix
  sparse_matrix_R <- sparseMatrix(i = rows_R, j = cols_R, x = data_values,
                                  dims = c(max(rows_R), max(cols_R)))
  
  summary(sparse_matrix_R)->pb2R
  
  read_csv(paste0('colnames_',SEG,'.txt'),col_names=F)->colnames
  names(colnames)<-"SRR"
  colnames$j<-1:nrow(colnames)
  pb2R%<>%merge(colnames,by="j")
  
  read_csv(paste0('rownames_',SEG,'.txt'),col_names=F)->rownames
  names(rownames)<-"DVG_ID"
  rownames$i<-1:nrow(rownames)
  pb2R%<>%merge(rownames,by="i")
  
  pb2R%<>%mutate(minStart=str_split_i(DVG_ID,"-",1))
  pb2R%<>%mutate(minEnd=str_split_i(str_split_i(DVG_ID,"\\^",2),"-",1))
  pb2R$minStart%<>%as.numeric()
  pb2R$minEnd%<>%as.numeric()#476163 (~10,000 duplications) across #8150 samples
  
  pb2R%<>%mutate(length=as.numeric(str_split_i(DVG_ID,":",2)))
  print(nrow(subset(pb2R,length==0)))
  pb2R%>%subset(length<1)->Ins#Insertions
  pb2R%<>%subset(length>0)
  write_csv(Ins,paste0('Deletions_Duplications/',toupper(SEG),'_Duplications.csv'))
  write_csv(pb2R,paste0('Deletions_Duplications/',toupper(SEG),'_Deletions.csv'))
}

#Checking this is correct with a random sample
# head SRR31347641_ViReMa_comb_Recombination_Results.bed
# track name=Virus_Recombinations description="Virus_Recombinations" graphType=junctions
# Consensus_SRR31347641_PA_cns_threshold_0.75_quality_20	62	141	Deletion	107	+/-	1372	722	GAGCTTGCGGAAAAAGCAAT|GAAAGAATATGGGGAAGATC	CACTTAGAAGTCTGTTTCAT|GTACTCGGATTTCCATTTTA
# Consensus_SRR31347641_PA_cns_threshold_0.75_quality_20	83	1987	Deletion	44	+/-	931	662	AAAGAATATGGGGAAGATCC|GAAAATCGAGACAAACAAAT	AGGGGTTTTCAGCTGAATCA|AGAAAATTGCTTCTCATTGT
# Consensus_SRR31347641_PA_cns_threshold_0.75_quality_20	207	1986	Deletion	97	+/-	992	1107	TAGAATCTGGCGATTCAAAT|GCATTATTGAAACACCGATT	GAGGGGTTTTCAGCTGAATC|AAGAAAATTGCTTCTCATTG
# Consensus_SRR31347641_PA_cns_threshold_0.75_quality_20	113	1933	Deletion	59	+/-	1403	869	ACAAACAAATTTGCCGCAAT|ATGCACACACTTAGAAGTCT	GAACATTGCTAGCAAAGTCT|GTGTTCAACAGCCTATATGC
# Consensus_SRR31347641_PA_cns_threshold_0.75_quality_20	60	1963	Deletion	34	+/-	1552	714	TCGAGCTTGCGGAAAAAGCA|ATGAAAGAATATGGGGAAGA	GCCTATATGCATCTCCTCAA|CTCGAGGGGTTTTCAGCTGA
# Consensus_SRR31347641_PA_cns_threshold_0.75_quality_20	170	1995	Deletion	74	+/-	1129	1159	TTCCATTTTATTGACGAACG|AGGCGAATCAATGATTGTAG	TCAGCTGAATCAAGAAAATT|GCTTCTCATTGTTCAGGCAC
# Consensus_SRR31347641_PA_cns_threshold_0.75_quality_20	186	219	Deletion	31	+/-	913	784	AACGAGGCGAATCAATGATT|GTAGAATCTGGCGATTCAAA	GATTCAAATGCATTATTGAA|ACACCGATTTGAGATAATCG
# Consensus_SRR31347641_PA_cns_threshold_0.75_quality_20	58	2063	Deletion	22	+/-	1955	471	TGTCGAGCTTGCGGAAAAAG|CAATGAAAGAATATGGGGAA	CGATCTTGGGGGGCTATATG|AAGCAATTGAGGAGTGCCTG
# Consensus_SRR31347641_PA_cns_threshold_0.75_quality_20	215	1923	Deletion	43	+/-	849	916	GGCGATTCAAATGCATTATT|GAAACACCGATTTGAGATAA	AAAGTATGCAGAACATTGCT|AGCAAAGTCTGTGTTCAACA

read_csv('Deletions_Duplications/PA_Deletions.csv')->PADels
PADels%>%subset(SRR=="SRR31347641")->samp
subset(samp,x==107)
#Bed quotes 62	141
#df quotes 60-63^140-143
#Should be 4 possible junctions therefore 3 matching bases at breakpoint
#Correct, ATG at BP 
#GAGCTTGCGGAAAAAGCAAT|GAAAGAATATGGGGAAGATC
#CACTTAGAAGTCTGTTTCAT|GTACTCGGATTTCCATTTTA

#Check total number of DVGs is correct
# wc -l SRR31347641_ViReMa_comb_Recombination_Results.bed
# 55 SRR31347641_ViReMa_comb_Recombination_Results.bed
c()->SRR31347641_nrow
for(SEG in toupper(segments)){
  read_csv(paste0('Deletions_Duplications/',toupper(SEG),'_Duplications.csv'))->In_temp
  c(SRR31347641_nrow,nrow(subset(In_temp,SRR=="SRR31347641")))->SRR31347641_nrow
  #read_csv(paste0('Deletions_Duplications/',toupper(SEG),'_Deletions.csv'))->Del_temp
  #c(SRR31347641_nrow,nrow(subset(Del_temp,SRR=="SRR31347641")))->SRR31347641_nrow
  
}
sum(SRR31347641_nrow) #53 rows... 1 row of the bed will be header but we're still 1 row short
#9 duplications, 1 insertion & rest deletions -- perhaps its the insertion that's gone 
#Yep 9 total in the Insertion files, it's the 

#Check some other segments with same sample
# tail SRR31347641_ViReMa_comb_Recombination_Results.bed
# Consensus_SRR31347641_NS_cns_threshold_0.75_quality_20	708	790	Deletion	1	+/-	5022	6280	TCTCTTGCTCCACTTCAAGC|AGTAGTTGTAAGGCTTGCAT	TGTGTCGCACTTCTTCAATC|AGCCACCTTATTTCTTCAAA
# Consensus_SRR31347641_MP_cns_threshold_0.75_quality_20	154	197	Deletion	2	+/-	5764	5344	TCGCTCACTGGGCACGGTGA|GCGTGAACACAAATCCCAAA	CCCCTTAGTCAGAGGTGACA|GGATTGGTCTTGTCTTTAGC
# Consensus_SRR31347641_NS_cns_threshold_0.75_quality_20	454	391	Duplication	4	+/-	9094	7986	ACTACTCAGAGCTTTCACTG|AAGAGGGAGCAATTGTCGGC	TGGATAAGAACATCATACTG|AAGGCAAACTTCAGTGTGAT
# Consensus_SRR31347641_NP_cns_threshold_0.75_quality_20	795	796	Ins:ACAGGACTTATGAGCCACTGATCCCCTCAG	1	+/-	816	739	TGAGCCACTGATCCCCTCAG|GATGAGAGCAGATCGTGCGA	TGAGCCACTGATCCCCTCAG|GATGAGAGCAGATCGTGCGA
# Consensus_SRR31347641_PA_cns_threshold_0.75_quality_20	113	1970	Deletion	1	+/-	260	159	TCTTGATTCAGCTGAAAACC|CCTCGAGTTGAGGAGATGCA	AGACTTCTAAGTGTGTGCAT|ATTGCGGCAAATTTGTTTGT
# Consensus_SRR31347641_PA_cns_threshold_0.75_quality_20	1849	1881	Deletion	1	+/-	184	211	ATTCTTTGAAAACAAATCAG|AAACATGGCCAATTGGAGAA	ATTGGAGAATCACCCAAAGG|GGTGGAGGAAGGCTCTATTG
# Consensus_SRR31347641_NP_cns_threshold_0.75_quality_20	963	907	Duplication	1	+/-	633	649	TTCTGGAGCAGACGGAAAGG|ATCAATTCCGACTAGAGAGT	AGCTGACTTTTGTGAGCTGG|ATTTTCATTCGGTCTGATGA
# Consensus_SRR31347641_NS_cns_threshold_0.75_quality_20	774	225	Duplication	1	+/-	4989	4847	CAATAGTCATTTTGAGTGCC|TCGTCGGATTCTTCCTCCAG	CAAGCAGTAGTTGTAAGGCT|TGCATAAATGTTATTTGTTC
# Consensus_SRR31347641_MP_cns_threshold_0.75_quality_20	450	197	Duplication	1	+/-	2515	2630	TCGCTCACTGGGCACGGTGA|GCGTGAACACAAATCCCAAA	GAATCAGCAATCTGTTCACA|GGTGGCACACACTAGGCCCA
# Consensus_SRR31347641_MP_cns_threshold_0.75_quality_20	610	197	Duplication	1	+/-	2522	2961	GCAAGCAGTGGAAGCCATGG|AGGTTGCTAGTCAGGCTAGG	TTTGGGATTTGTGTTCACGC|TCACCGTGCCCAGTGAGCGA

read_delim("FluDVG_Dataset_Report_22Sept25.tsv")->report

  list("Birds of Prey"=c(
    "accipiter cooperii", "accipiter striatus", "accipitridae sp.", "bald eagle", "barn owl",
    "barred owl", "bubo scandiacus", "bubo virginianus", "burrowing owl", "buteo jamaicensis",
    "buteo lineatus", "cooper's hawk", "crested caracara", "falco peregrinus", "falcon",
    "golden eagle", "great horned owl", "haliaeetus leucocephalus", "harris hawk", "hawk",
    "northern harrier", "osprey", "owl", "peregrine", 'pefa', "red tailed hawk",
    "red-shouldered hawk", "red-tailed hawk", "rough-legged hawk", "sharp-shinned hawk",
    "snowy owl", "strigiformes sp.", "strix varia", "swanson's hawk"
  ),
  "Canines"=c(
    "fox", "red fox"
  ),
  "Cattle"=c
   ( "cattle")
  ,
  "Cranes & Waders"=c(
    "antigone canadensis", "crane", "sand crane", "sandhill crane")
  ,
  "Felines"=c(
    "bobcat", "cat", "cheetah", "cougar", "domestic cat", "domestic-cat", "feline",
    "geoffroy's cat", "lion", "lynx", "mountain lion", "savannah cat", "serval", "tiger")
  ,
  "Grackles & Allies"=c(
    "common grackle", "comon-grackle", "grackle")
  ,
  "Gulls & Shorebirds"=c(
    "american white pelican", "ardea herodias", "black-crowned night-heron",
    "bonaparte's gull", "brandt goose", "brown pelican", "calidris alba", "caspian tern",
    "double-crested cormorant", "dove", "dunlin", "eared grebe", "egret",
    "eurasian collared dove", "glaucous gull", "great black-backed gull",
    "great black-backed gulll", "great blue heron", "great egret", "gull", "heron",
    "herring gull", "ibis", "laridae sp.", "larus argentatus", "larus delawarensis",
    "larus sp.", "laughing gull", "mourning dove", "pelecanidae sp.",
    "pelecanus erythrorhynchos", "pelecanus occidentalis", "pelican", "phalacrocoracidae sp.",
    "phalarope", "pigeon", "ring-billed gull", "rock pigeon", "sanderling", "snowy egret",
    "snowy plover", "tern", "thalasseus maximus", "western gull", "western sandpiper",
    "white-faced ibis", "white-winged dove")
  ,
  "Marine Mammals"=c(
    "bottlenose dolphin", "dolphin", "harbor seal")
  ,
  "Milk Products"=c(
    "cattle milk product", '_retail', 'bulk', 'cattle_"milk,', 'cattle_milk', 'milk', 'product_milk', 'tank')
  ,
  "other"=c(
    "arinae sp.", "aves sp.", "avian", "hosp", "pet food", "raw pet food",
    "white-faced ibis")
,
  "Poultry"=c(
    "callipepla sp.", "chicken", "chukar", "emu", "gallus gallus", "guinea", "guinea fowl",
    "guineafowl", "meleagris gallopavo", "melegris gallopavo", "numididae sp.", "partridge",
    "phasianidae sp.", "phasianus colchicus", "pheasant", "quail", "turkey", "wild turkey")
  ,
  "Rodents"=c(
    "black rat", "deer mouse", "house mouse", "house-mouse", "mouse", "norway rat", "rat")
  ,
  "Scavengers"=c(
    "black vulture", "cathartes aura", "cathartidae sp.", "coragyps atratus", "ermine",
    "mink", "opossum", "raccoon", "skunk", "turkey vulture", "vulture", "weasel")
  ,
  "Songbirds"=c(
    "american crow", "american robin", "blackbird", "blue jay", "common grackle",
    "common raven", "comon-grackle", "corvidae sp.", "corvus brachyrhynchos", "corvus corax",
    "corvus ossifragus", "corvus sp.", "crow", "dark-eyed junco", "european starling",
    "grackle", "great-tailed grackle", "house sparrow", "raven", "songbird", "sparrow",
    "starling", "swallow", "western kingbird")
  ,
  "Ungulates"=c(
    "alpaca", "goat", "pig")
  ,
  "Waterfowl"=c(
    "american black duck", "american wigeon", "anas acuta", "anas crecca", "anas platyrhynchos",
    "anas rubripes", "anas sp.", "anser albifrons", "anser anser", "anser caerulescens",
    "anser rossii", "anser sp.", "aythya affinis", "aythya americana", "aythya collaris",
    "black duck", "black scoter", "blue-winged teal", "branta canadensis", "bucephala clangula",
    "bufflehead", "cackling goose", "cairina moschata", "canada goose", "cago", "canvasback",
    "common eider", "common goldeneye", "common loon", "common merganser", "cygnus atratus",
    "cygnus buccinator", "cygnus columbianus", "cygnus olor", "cygnus sp.", "duck", "gadwall",
    "ganada goose", "gavia immer", "goose", "greater scaup", "green-winged teal",
    "hooded merganser", "lesser scaup", "lesser snow goose", "lophodytes cucullatus", "mallard",
    "mallard duck", "mallard x american black duck hybrid", "mareca americana", "mareca strepera",
    "merganser", "mergus merganser", "mottled duck", "mute swan", "northern pintail",
    "northern shoveler", "red-breasted merganser", "ring-necked duck", "rock goose",
    "ross's goose", "ruddy duck", "scoter", "sibirionetta formosa", "snow goose",
    "spatula clypeata", "spatula discors", "surf scoter", "swan", "teal", "trumpeter swan",
    "tundra swan", "white-winged scoter", "wood duck")
  )->GPTHostGroups
  
  cbind(rep(names(GPTHostGroups)[1],length(GPTHostGroups[[1]])),
        GPTHostGroups[[1]])->hostTab
  for(i in 2:length(GPTHostGroups)){
    cbind(rep(names(GPTHostGroups)[i],length(GPTHostGroups[[i]])),
          GPTHostGroups[[i]])->hostTab_temp
    hostTab%<>%rbind(hostTab_temp)
  }

  hostTab%>%as.data.frame()%>%dplyr::rename("HostGroup"="V1",
                                            "Host"="V2")%>%write_csv("GPT_HostGroups.csv")
