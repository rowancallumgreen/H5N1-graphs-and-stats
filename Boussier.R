clipr::read_clip_tbl()->Bous
library(tidyverse)
ggplot(Bous,aes(Concentration,Frequency/Concentration))+
  geom_point(aes(shape=Segment,
                 fill=DVG.size),size=5)+
  scale_shape_manual(values=c(21,22))+
  scale_x_log10(name="Known Frequency")+
  scale_fill_distiller(palette="Spectral")+
  facet_wrap(~Method)+
  theme_bw()+
  geom_hline(yintercept=1)+
  ylab("Estimated / Known Frequency")+
  scale_y_continuous(breaks=c(0,1,seq(2.5,12.5,by=2.5)))
