import { util } from '@kit.ArkTS';

export class ListModel{
  key: string = util.generateRandomUUID(true);
  name: string;
  icon: Resource;

  constructor(name: string, icon: Resource) {
    this.name = name;
    this.icon = icon;
  }
}

export class StoreListModel{
  key: string = util.generateRandomUUID(true);
  name: string;
  icon: Resource;
  star:number;

  constructor(name: string, icon: Resource,star:number) {
    this.name = name;
    this.icon = icon;
    this.star=star;
  }
}

export class DividerTmp {
  strokeWidth: Length = 1
  startMargin: Length = 60
  endMargin: Length = 10
  color: ResourceColor = '#ffe9f0f0'

  constructor(strokeWidth: Length, startMargin: Length, endMargin: Length, color: ResourceColor) {
    this.strokeWidth = strokeWidth
    this.startMargin = startMargin
    this.endMargin = endMargin
    this.color = color
  }
}