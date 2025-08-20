@Observed
export class PersonModel {
  user_id: string;
  name: string;
  gender: string;
  age: number;
  login_type: string;
  login_id: string;
  location: string;

  constructor(
    user_id: string = "xxxxx",
    name: string = "小豌豆",
    gender: string = "无性别",
    age: number = 20,
    login_type: string = "email",
    login_id: string = "wusuowei@gmail.com",
    location: string = "klcc"
  ) {
    this.user_id = user_id;
    this.name = name;
    this.gender = gender;
    this.age = age;
    this.login_type = login_type;
    this.login_id = login_id;
    this.location = location;
  }
}

export class accessValidModel{
  user_id:string;
  access_token:string;
  is_active:boolean;
  expires_at:string;
  person_info:PersonModel;
  constructor(user_id:string,
  access_token:string,
  is_active:boolean,
  expires_at:string,
    person_info:PersonModel
  ) {
    this.user_id=user_id;
    this.access_token=access_token;
    this.is_active=is_active;
    this.expires_at=expires_at;
    this.person_info=person_info
  }
}