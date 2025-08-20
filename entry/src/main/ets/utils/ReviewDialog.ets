@CustomDialog
export  struct ReviewDialog {
  @State starRating: number = 0
  @State reviewText: string = ''
  onSubmit!: (rating: number, text: string) => void
  controller!: CustomDialogController

  build() {
    Column()
      {
      // 标题
      Text('请评分与评价')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 12 })

      // 星级选择
      Row()
      {
        ForEach([1, 2, 3, 4, 5], (value: number) => {
          Image(this.starRating >= value
            ? $r('app.media.fullstar')
            : $r('app.media.noStar'))
            .width(32)
            .height(32)
            .margin({ right: 6 })
            .onClick(() => {
              this.starRating = value
            })
        })
      }
      .justifyContent(FlexAlign.Center)
      .margin({ bottom: 16 })

        // 输入框
      TextInput({ placeholder: '请输入评价内容...' })

        .onChange((value: string) => {
          this.reviewText = value
        })
        .height(80)
        .border({ width: 1, color: '#CCC' })
        .borderRadius(8)
        .padding(10)

      // 提交按钮
      Button('提交')
        .margin({ top: 20 })
        .backgroundColor('#007AFF')
        .fontColor('#FFFFFF')
        .fontWeight(FontWeight.Bold)
        .padding({ top: 10, bottom: 10, left: 20, right: 20 })
        .borderRadius(8)
        .onClick(() => {
          this.onSubmit(this.starRating, this.reviewText)
          this.controller.close()
        })
    }
    .padding(20)
    .width('90%')
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
  }
}
