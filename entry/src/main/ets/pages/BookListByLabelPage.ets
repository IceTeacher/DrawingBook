import BookItemCard from '../components/BookItemCard';
import LoadingItemPage from '../components/LoadingItem';
import { http } from '@kit.NetworkKit';
import router from '@ohos.router';

interface LabelBook {
  goods_id: string
}

interface LabelBookResponse {
  data: LabelBookData
}

interface LabelBookData {
  list: LabelBook[]
}

class LabelBookSource implements IDataSource {
  private books: LabelBook[] = []
  private listeners: DataChangeListener[] = []

  totalCount(): number {
    return this.books.length
  }

  getData(index: number): LabelBook {
    return this.books[index]
  }

  registerDataChangeListener(listener: DataChangeListener): void {
    if (this.listeners.indexOf(listener) === -1) {
      this.listeners.push(listener)
    }
  }

  unregisterDataChangeListener(listener: DataChangeListener): void {
    const index: number = this.listeners.indexOf(listener)
    if (index !== -1) {
      this.listeners.splice(index, 1)
    }
  }

  append(books: LabelBook[]): void {
    for (const book of books) {
      const index: number = this.books.length
      this.books.push(book)
      for (const listener of this.listeners) {
        listener.onDataAdd(index)
      }
    }
  }
}

@Entry
@Component
struct BookListByLabelPage {
  // 设置沉浸式安全区域
  @StorageProp('bottomRectHeight')
  bottomRectHeight: number = 0;
  @StorageProp('topRectHeight')
  topRectHeight: number = 0;
  private bookListByLabel: LabelBookSource = new LabelBookSource()
  @State page: number = 1
  @State canLoad: boolean = true
  @State url: string = ""

  // 请求达人精选方法
  async getBookListByLabel(page: number) {
    this.canLoad = false
    let params: ESObject = router.getParams() as ESObject;
    let httpObject = http.createHttp();
    if (params.id < 674) {
      this.url =
        "https://van.mama.cn/hb/api/goods/getTalentGoodsList?perpage=10&goods_type=1&goods_position=" +
          (page * 10 - 1) + "&attr_val_id=" +
        params.id
    } else {
      this.url = "https://van.mama.cn/hb/api/goods/getTalentGoodsList?perpage=10&goods_type=1&goods_position=" +
        (page * 10 - 1) + "&tag_id=" +
      params.id
    }

    const res: http.HttpResponse = await httpObject.request(this.url)
    const result: LabelBookResponse = JSON.parse(res.result as string) as LabelBookResponse
    this.bookListByLabel.append(result.data.list)
    this.canLoad = true
    // httpObject.destroy();
  }

  aboutToAppear(): void {
    this.getBookListByLabel(1)
  }

  build() {
    Column() {
      // 模块主体
      List() {
        LazyForEach(this.bookListByLabel, (item: LabelBook) => {
          ListItem() {
            BookItemCard({
              bookItem: [item],
              descMaxLines: 3,
              isShowAvatar: false,
              isShowLabel: true
            })
          }.onClick(() => {
            router.pushUrl({
              url: "pages/BookDetailPage",
              params: {
                id: item.goods_id
              }
            })
          })
        }, (item: LabelBook, index: number) => `${item.goods_id}_${index}`)
        ListItem() {
          LoadingItemPage()
        }
      }
      .width("100%")
      .padding({ top: px2vp(this.topRectHeight), left: 20, right: 20 })
      .onScrollIndex((start, end) => {
        console.log("start,end:", start, end)
        if (end == this.page * 10 - 1 && this.canLoad) {
          this.page++
          this.getBookListByLabel(this.page)
        }
      })
    }
  }
}