export class StoreReviewWithReply {
  reply_id?: string;       // 回复某个评论时需要
  reply_user?: string;
  comment!: string;
  timestamp!: string;

  constructor() {
  }
}

export class ReviewPersonModel {
  store_type!: 'review_create' | 'review_to' | 'review_user'; // 限定类型
  store_id!: string;
  user_id!: string;
  review_id?: string;      // 只有评论或回复时需要
  store_review!: StoreReviewWithReply;
  access_token!:string;
}


export class ReviewReplyResponse {
  reply_id!: string;
  review_id!: string;
  user_id!: string;
  user_name!:string
  comment!: string;
  created_at!: string;
  reply_to_comment: string | null = null;
  reply_user: string | null = null;
}

export class ReviewCreateResponse {
  review_id!: string;
  store_id!: string;
  user_id!: string;
  user_name!:string
  comment!: string;
  created_at!: string;
  replies: ReviewReplyResponse[] = [];
}