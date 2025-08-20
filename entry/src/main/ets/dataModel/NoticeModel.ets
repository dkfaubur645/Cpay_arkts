/*
 * Copyright (c) 2024 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

export class NoticeModel {
  id: number;        //通知ID
  uri: ResourceStr;   //通知图标
  title: ResourceStr;  //通知主题
  content: ResourceStr;  //内容内容
  collections: number;   //收藏次数
  isCollection: boolean; //当前收藏状态
  type: number;          //通知类型 "系统" | "互动" | "活动"
  time: string;         // 🆕 添加时间字段
  isRead: boolean;      // 🆕 已读标识

  constructor(id: number, uri: ResourceStr, title: ResourceStr, content: ResourceStr,
    collections: number, isCollection: boolean, type: number,time:string,isRead:boolean) {
    this.id = id;
    this.uri = uri;
    this.title = title;
    this.content = content;
    this.collections = collections;
    this.isCollection = isCollection;
    this.type = type;
    this.time=time;
    this.isRead=isRead;
  }

  toString(): string {
    return this.id.toString() + '  ' + this.title;
  }
}

export class UserOperationModel{
  id: number;
  action:string;
  user_id:string;
  access_token:string;

  constructor(  id: number, action:string,
  user_id:string,
  access_token:string) {
    this.id=id;
    this.action=action;
    this.user_id=user_id;
    this.access_token=access_token
  }
}