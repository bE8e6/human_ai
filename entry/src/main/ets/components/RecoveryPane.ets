@Component
export struct RecoveryPane {
  @Link email: string;
  @Link code: string;
  @Link password: string;
  @Prop busy: boolean = false;
  @Prop requested: boolean = false;
  @Prop expiresAt: number = 0;
  onBack: () => void = () => {};
  onRequest: () => void = () => {};
  onReset: () => void = () => {};
  build() {
    Scroll() {
      Column({space:16}) {
        Row({space:12}) {
          Button('返回登录').height(48).borderRadius(24).fontSize(14).backgroundColor(Color.Transparent).fontColor($r('app.color.accent')).onClick(() => {this.onBack();})
          Text('找回密码').fontSize(26).fontWeight(FontWeight.Bold)
        }.width('100%')
        Text('邮箱').fontSize(14).fontColor($r('app.color.text_primary'))
        TextInput({text:this.email,placeholder:'邮箱地址'}).type(InputType.Email).height(56).borderRadius(12).backgroundColor($r('app.color.inactive')).fontColor($r('app.color.text_primary')).maxLength(254)
          .onChange((value:string) => {this.email=value;}).accessibilityText('找回密码的邮箱')
        Button(this.requested?'重新发送':'获取验证码').height(48).borderRadius(24).fontSize(14).backgroundColor(Color.Transparent).fontColor($r('app.color.accent')).enabled(!this.busy && this.email.includes('@'))
          .onClick(() => {this.onRequest();})
        if (this.requested) {
          Text('有效至 '+new Date(this.expiresAt).toLocaleTimeString())
            .fontSize(13).fontColor($r('app.color.text_secondary'))
          Text('验证码').fontSize(14).fontColor($r('app.color.text_primary'))
          TextInput({text:this.code,placeholder:'验证码'}).type(InputType.Number).height(56).borderRadius(12).backgroundColor($r('app.color.inactive')).fontColor($r('app.color.text_primary')).maxLength(6)
            .onChange((value:string) => {this.code=value;}).accessibilityText('密码找回验证码')
          Text('新密码').fontSize(14).fontColor($r('app.color.text_primary'))
          TextInput({text:this.password,placeholder:'新密码'}).type(InputType.Password).height(56).borderRadius(12).backgroundColor($r('app.color.inactive')).fontColor($r('app.color.text_primary')).maxLength(128)
            .onChange((value:string) => {this.password=value;}).accessibilityText('找回后使用的新密码')
          Button('重置密码').height(48).borderRadius(24).fontSize(14).backgroundColor($r('app.color.accent')).fontColor($r('app.color.on_accent'))
            .enabled(!this.busy && /^\d{6}$/.test(this.code) && this.password.length>=8)
            .onClick(() => {this.onReset();})

        }
      }.padding(24).width('100%').alignItems(HorizontalAlign.Start)
    }.width('100%').height('100%')
  }
}
