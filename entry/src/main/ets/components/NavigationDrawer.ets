import { UnreadTotals } from '../common/Api';
import { UiStyle } from '../common/UiStyle';

@Component
export struct NavigationDrawer {
  @Prop myName: string = '';
  @Prop displayName: string = '';
  @Prop selected: string = 'discover';
  @Prop persistent: boolean = false;
  @Prop @Watch('resetScroll') open: boolean = false;
  @Prop unread: UnreadTotals = { user: 0, ai: 0 };
  private scroller: Scroller = new Scroller();
  onNavigate: (destination: string) => void = () => {};
  onClose: () => void = () => {};
  private resetScroll(): void { if (this.open) this.scroller.scrollEdge(Edge.Top); }

  @Builder
  destination(label: string, value: string, icon: Resource, count: number = 0) {
    Button({ type: ButtonType.Normal, stateEffect: true }) {
      Row({ space: 16 }) {
        Image(icon).width(24).height(24)
          .fillColor(this.selected === value ? $r('app.color.accent') : $r('app.color.text_secondary'))
          .accessibilityLevel('no')
        Text(label).fontSize(15).fontWeight(this.selected === value ? FontWeight.Bold : FontWeight.Medium)
          .fontColor(this.selected === value ? $r('app.color.accent') : $r('app.color.text_primary')).layoutWeight(1)
          .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
        if (count > 0) {
          Text(count > 99 ? '99+' : count.toString()).fontSize(12).fontColor($r('app.color.accent'))
        }
      }.width('100%')
    }.width('100%').height(56).padding({ left: 16, right: 16 }).borderRadius(28)
      .backgroundColor(this.selected === value ? $r('app.color.bubble_self') : Color.Transparent)
      .accessibilityText(label + (this.selected === value ? '，当前页面' : '') + (count > 0 ? '，' + count + '条未读' : ''))
      .onClick(() => { this.onNavigate(value); })
  }

  build() {
    Column({ space: 8 }) {
      Row() {
        Text('human-ai').fontSize(24).fontWeight(FontWeight.Bold).fontColor($r('app.color.accent')).layoutWeight(1)
        Button({ type: ButtonType.Normal }) {
          Image($r('app.media.nav_close')).width(24).height(24).fillColor($r('app.color.text_secondary')).accessibilityLevel('no')
        }.width(48).height(48).borderRadius(24).backgroundColor(Color.Transparent)
          .visibility(this.persistent ? Visibility.None : Visibility.Visible)
          .accessibilityText('关闭导航菜单').onClick(() => { this.onClose(); })
      }.width('100%').padding({ left: 16, right: 4 })
      Row({ space: 12 }) {
        Text((this.displayName || this.myName).substring(0, 1).toUpperCase()).width(40).height(40).borderRadius(20)
          .textAlign(TextAlign.Center).fontSize(20).fontWeight(FontWeight.Bold)
          .backgroundColor($r('app.color.bubble_self')).fontColor($r('app.color.accent'))
        Column({ space: 4 }) {
          Text(this.displayName || this.myName).fontSize(16).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_primary'))
            .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
          Text('@' + this.myName).fontSize(12).fontColor($r('app.color.text_secondary'))
            .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
        }.layoutWeight(1).alignItems(HorizontalAlign.Start)
      }.width('100%').padding(16)
      Divider().color($r('app.color.border')).margin({ bottom: 8 })
      Scroll(this.scroller) {
        Column({ space: 4 }) {
          this.destination('发现 AI', 'discover', $r('app.media.nav_discover'))
          this.destination('我的对话', 'conversations', $r('app.media.nav_chat'), this.unread.user)
          this.destination('AI 工作台', 'ai', $r('app.media.nav_ai'), this.unread.ai)
          Divider().color($r('app.color.border')).margin({ top: 12, bottom: 12 })
          this.destination('个人设置', 'settings', $r('app.media.nav_settings'))
          this.destination('黑名单', 'blocks', $r('app.media.nav_shield'))
          this.destination('我的举报', 'reports', $r('app.media.nav_report'))
          this.destination('服务提醒', 'notices', $r('app.media.nav_bell'))
          Divider().color($r('app.color.border')).margin({ top: 12, bottom: 12 })
          this.destination('隐私政策', 'privacy', $r('app.media.nav_shield'))
          this.destination('社区规则', 'rules', $r('app.media.nav_report'))
        }.width('100%').padding({ bottom: 16 })
      }.layoutWeight(1).width('100%').scrollBar(BarState.Off)
    }.width('100%').height('100%').padding({ left: 12, right: 12, top: 8 })
      .backgroundColor($r('app.color.surface')).borderRadius({ topRight: UiStyle.cardRadius, bottomRight: UiStyle.cardRadius })
      .shadow(this.open ? (this.persistent ? UiStyle.cardElevation : UiStyle.drawerElevation) : undefined)
  }
}
