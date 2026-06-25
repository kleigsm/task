import { C_BG, C_CARD, C_TEXT1, C_TEXT2, C_TEXT3, C_PRIMARY, C_RED, C_BORDER,
  S_XS, S_SM, S_MD, S_LG, S_XL, R_LG, F_CAPT, F_SM, F_BODY, F_H3 } from '../common/Constants'
import { VNotification } from '../common/Models'
import { MOCK_NOTIFICATIONS } from '../common/MockData'
import { api } from '../common/ApiClient'
import { UserManager } from '../common/UserManager'
import router from '@ohos.router'

class ConvItem {
  userId: string = ''; displayName: string = ''; avatar: string = ''; lastMsg: string = ''; time: string = ''; unread: number = 0
}

@Component export struct NotificationsPage {
  @State tab: number = 0
  @State notifications: VNotification[] = MOCK_NOTIFICATIONS
  @State conversations: ConvItem[] = []
  private myId: string = UserManager.getInstance().getCurrentUser().id

  aboutToAppear(): void {
    if (api.isConnected()) {
      api.fetchConversations(this.myId)
      api.onMessage((type: string, data: Record<string, Object>) => {
        if (type === 'msg:conversations' && data['conversations']) {
          this.conversations = data['conversations'] as ConvItem[]
        }
      })
    }
  }

  getUnread(): number { return this.notifications.filter(n => !n.read).length }
  markAllRead(): void {
    this.notifications.forEach(n => { n.read = true })
    this.notifications = [...this.notifications]
  }
  getIcon(type: string): string {
    switch (type) { case 'like': return '❤️'; case 'collect': return '⭐'; case 'comment': return '💬'; case 'follow': return '👋'; case 'reply': return '↩️'; default: return '🔔' }
  }

  build() {
    Column() {
      Row() {
        Text('动态').fontSize(F_H3).fontColor(C_TEXT1).fontWeight(FontWeight.Bold).layoutWeight(1)
        if (this.tab === 0 && this.getUnread() > 0) {
          Text('全部已读').fontSize(F_SM).fontColor(C_PRIMARY).onClick(() => { this.markAllRead() })
        }
      }.width('100%').padding({ left: S_LG, right: S_LG, top: S_SM + 2, bottom: S_SM }).backgroundColor(C_CARD)

      Row() {
        ForEach(['通知', '私信'], (t: string, i: number) => {
          Text(t).fontSize(F_BODY).fontColor(this.tab === i ? C_PRIMARY : C_TEXT2)
            .fontWeight(this.tab === i ? FontWeight.Bold : FontWeight.Normal)
            .layoutWeight(1).textAlign(TextAlign.Center).padding({ top: S_MD, bottom: S_MD })
            .borderWidth({ bottom: this.tab === i ? 2 : 0 }).borderColor(this.tab === i ? C_PRIMARY : Color.Transparent)
            .onClick(() => { this.tab = i })
        }, (t: string, i: number) => i.toString())
      }.width('100%').backgroundColor(C_CARD)

      if (this.tab === 0) {
        // 通知
        if (this.notifications.length === 0) {
          Column() {
            Text('🔔').fontSize(40).margin({ bottom: S_MD })
            Text('暂无通知').fontSize(F_BODY).fontColor(C_TEXT2)
          }.layoutWeight(1).width('100%').justifyContent(FlexAlign.Center)
        } else {
          List() {
            ForEach(this.notifications, (n: VNotification) => {
            ListItem() {
              Row() {
                Stack() {
                  Text(this.getIcon(n.type)).fontSize(24)
                  if (!n.read) { Circle({ width: 8, height: 8 }).fill(C_RED).position({ x: 20, y: 0 }) }
                }.margin({ right: S_MD })
                Column() {
                  Row() {
                    Text(n.fromUser.displayName).fontSize(F_BODY).fontColor(C_TEXT1).fontWeight(FontWeight.Medium)
                    Text(' ' + n.content).fontSize(F_BODY).fontColor(C_TEXT2)
                  }
                  Text(n.createdAt).fontSize(F_CAPT).fontColor(C_TEXT3).margin({ top: 2 })
                }.layoutWeight(1).alignItems(HorizontalAlign.Start)
              }.width('100%').padding({ left: S_LG, right: S_LG, top: S_MD, bottom: S_MD })
              .backgroundColor(n.read ? C_BG : C_CARD)
              .onClick(() => {
                n.read = true; this.notifications = [...this.notifications]
                if (n.postId) router.pushUrl({ url: 'pages/PostDetailPage', params: { postId: n.postId } })
              })
            }
          }, (n: VNotification) => n.id)
          }.layoutWeight(1).width('100%')
        }
      } else {
        // 私信
        List() {
          if (this.conversations.length === 0) {
            ListItem() { Text('暂无消息').fontSize(F_BODY).fontColor(C_TEXT3).width('100%').textAlign(TextAlign.Center).padding(60) }
          }
          ForEach(this.conversations, (c: ConvItem) => {
            ListItem() {
              Row() {
                Text(c.avatar || '👤').fontSize(32).margin({ right: S_MD })
                Column() {
                  Text(c.displayName).fontSize(F_BODY).fontColor(C_TEXT1).fontWeight(FontWeight.Medium)
                  Text(c.lastMsg || '').fontSize(F_SM).fontColor(C_TEXT3).maxLines(1)
                }.layoutWeight(1).alignItems(HorizontalAlign.Start)
                if (c.unread > 0) {
                  Text(c.unread.toString()).fontSize(F_CAPT).fontColor('#FFFFFF').backgroundColor('#FF4757')
                    .borderRadius(8).padding({ left: 6, right: 6, top: 1, bottom: 1 })
                }
              }.width('100%').padding({ left: S_LG, right: S_LG, top: S_MD, bottom: S_MD })
              .onClick(() => { router.pushUrl({ url: 'pages/MessagesPage' }) })
            }
          }, (c: ConvItem) => c.userId)
        }.layoutWeight(1).width('100%')
      }
    }.width('100%').height('100%').backgroundColor(C_BG)
  }
}
