import { AppConfig } from '../common/AppConfig';

@Component
export struct LoginPane {
  @Link baseUrl: string;
  @Link username: string;
  @Link password: string;
  @Link loginMode: string;
  @Link termsAccepted: boolean;
  @Prop busy: boolean = false;
  @State submitted: boolean = false;
  @State showDevelopment: boolean = false;
  onAuthenticate: (register: boolean) => void = () => {};
  onRecovery: () => void = () => {};
  onPolicy: (kind: string) => void = () => {};
  onSaveBase: () => void = () => {};
  private submit(): void {
    this.submitted = true;
    if (!/^[a-zA-Z0-9_]{3,24}$/.test(this.username.trim()) || this.password.length < 8) return;
    if (this.loginMode==='register' && !this.termsAccepted) return;
    this.onAuthenticate(this.loginMode === 'register');
  }
  build() {
    Scroll() {
      Column({ space: 16 }) {
        Column({ space: 8 }) {
        Text('human-ai').fontSize(32).fontWeight(FontWeight.Bold).fontColor($r('app.color.accent'))

        }.width('100%').alignItems(HorizontalAlign.Start).padding({ top: 32, bottom: 8 })
        Column({ space: 16 }) {
        Text(this.loginMode === 'register' ? '创建账号' : '欢迎回来').fontSize(24).fontWeight(FontWeight.Bold)
        Text('用户名').fontSize(14).fontColor($r('app.color.text_primary'))
        TextInput({ text: this.username, placeholder: '3–24位' }).height(56).borderRadius(12).backgroundColor($r('app.color.inactive')).fontColor($r('app.color.text_primary')).maxLength(24)
          .onChange((value: string) => { this.username = value; }).accessibilityText('用户名')
        if (this.submitted && !/^[a-zA-Z0-9_]{3,24}$/.test(this.username.trim())) {
          Text('格式有误').fontSize(13).fontColor($r('app.color.error'))
        }
        Text('密码').fontSize(14).fontColor($r('app.color.text_primary'))
        TextInput({ text: this.password, placeholder: '8–128位' }).type(InputType.Password).height(56).borderRadius(12).backgroundColor($r('app.color.inactive')).fontColor($r('app.color.text_primary')).maxLength(128)
          .onChange((value: string) => { this.password = value; }).onSubmit(() => { this.submit(); })
          .accessibilityText('密码')
        if (this.submitted && this.password.length < 8) {
          Text('至少8位').fontSize(13).fontColor($r('app.color.error'))
        }
        if (this.loginMode==='register') {
          Row({space:8}) {
            Checkbox({name:'policy'}).select(this.termsAccepted).onChange((value:boolean) => {this.termsAccepted=value;})
              .accessibilityText('同意隐私政策和使用规则')
            Text('同意条款').layoutWeight(1).fontSize(14)
          }.width('100%')
        }
        Row({ space: 12 }) {
          Button('隐私政策').height(48).fontSize(13).backgroundColor(Color.Transparent).fontColor($r('app.color.accent')).onClick(() => { this.onPolicy('privacy'); })
          Button('使用规则').height(48).fontSize(13).backgroundColor(Color.Transparent).fontColor($r('app.color.accent')).onClick(() => { this.onPolicy('rules'); })
        }
        Button(this.busy ? '正在处理…' : this.loginMode === 'register' ? '注册并登录' : '登录').height(48).borderRadius(24).fontSize(14).backgroundColor(Color.Transparent).fontColor($r('app.color.accent')).width('100%')
          .backgroundColor($r('app.color.accent')).fontColor($r('app.color.on_accent')).enabled(!this.busy && (this.loginMode!=='register' || this.termsAccepted)).onClick(() => { this.submit(); })
        Row({ space: 8 }) {
          Button(this.loginMode === 'register' ? '返回登录' : '创建账号').height(48).borderRadius(24).fontSize(14).backgroundColor(Color.Transparent).fontColor($r('app.color.accent'))
          .enabled(!this.busy).onClick(() => {
            this.loginMode = this.loginMode === 'register' ? 'login' : 'register';
            this.submitted = false;
            this.password = '';
            this.termsAccepted = false;
          })
          if (this.loginMode==='login') {Button('忘记密码').height(48).borderRadius(24).fontSize(14).backgroundColor(Color.Transparent).fontColor($r('app.color.accent')).enabled(!this.busy).onClick(() => {this.onRecovery();})}
        }.width('100%').justifyContent(FlexAlign.SpaceBetween)
        }.padding(24).width('100%').alignItems(HorizontalAlign.Start).backgroundColor($r('app.color.surface')).borderRadius(24)

        if (AppConfig.development) {
          Button(this.showDevelopment ? '收起设置' : '开发设置').height(48).fontSize(12).backgroundColor(Color.Transparent).fontColor($r('app.color.text_secondary')).onClick(() => { this.showDevelopment = !this.showDevelopment; })
          if (this.showDevelopment) {

          TextInput({ text: this.baseUrl, placeholder: '服务地址' })
            .height(56).borderRadius(12).backgroundColor($r('app.color.inactive')).fontColor($r('app.color.text_primary'))
            .onChange((value: string) => { this.baseUrl = value; }).accessibilityText('开发服务地址')
          Button('保存地址').height(48).borderRadius(24).fontSize(14).backgroundColor(Color.Transparent).fontColor($r('app.color.accent')).enabled(!this.busy).onClick(() => {this.onSaveBase();})
          }
        }

      }.padding(24).width('100%').constraintSize({ maxWidth: 560 })
    }.width('100%').height('100%')
  }
}
