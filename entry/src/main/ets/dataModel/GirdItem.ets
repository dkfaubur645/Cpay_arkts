
export default class GridItem{
  title:Resource;
  image:Resource;
  other?:Resource;

  constructor(title:Resource,image:Resource,other?:Resource) {
    this.title=title;
    this.image=image;
    this.other=other;
  }
}

