# devix-bridge v2

devix scriptlerinin **ESX, qbx_core ve qb-core** üzerinde aynı kodla çalışmasını sağlayan uyumluluk katmanı.

## İndir

- Sayfa: https://github.com/fivemlab/devix-bridge
- Zip: https://github.com/fivemlab/devix-bridge/archive/refs/heads/main.zip

Zip'i açınca klasör adı `devix-bridge-main` olur. Adını `devix-bridge` yapıp `resources` içine koy.

```bash
git clone https://github.com/fivemlab/devix-bridge.git
```

## Kurulum
1. `devix-bridge` klasörünü `resources` içine koy.
2. `server.cfg` içinde, framework'ten ve envanterden **sonra**, devix scriptlerinden **önce** başlat:
   ```cfg
   ensure qbx_core        # ya da qb-core / es_extended
   ensure ox_inventory    # kullandığın envanter
   ensure devix-bridge
   ensure devix-...       # devix scriptleri
   ```
3. Hepsi bu. Framework ve sağlayıcılar otomatik bulunur.

## Desteklenenler
| Tür | Otomatik seçim sırası | Yedek |
|---|---|---|
| framework | qbx_core → qb-core → es_extended | — |
| envanter (sunucu) | devix-inventory → ox_inventory → qs-inventory → qb-inventory | framework'ün kendi envanteri (ESX) |
| bildirim | ox_lib | framework bildirimi |
| target (istemci) | ox_target → qb-target | — |
| ilerleme çubuğu (istemci) | ox_lib → progressbar | — |
| metin kutusu (istemci) | ox_lib | qb-core DrawText / esx_textui |
| araç anahtarı (sunucu) | qbx_vehiclekeys → qb-vehiclekeys → wasabi_carlock → Renewed-Vehiclekeys → MrNewbVehicleKeys → qs-vehiclekeys → cd_garage → okokGarage | yok (anahtarsız, işlem başarılı sayılır) |
| yakıt | ox_fuel → LegacyFuel → cdn-fuel → ps-fuel → lc_fuel → Renewed-Fuel → okokGasStation → rcore_fuel | oyunun kendi yakıt değeri |
| meslek kasası (sunucu) | Renewed-Banking → qb-banking → okokBanking → esx_addonaccount | — |
| görünüm (karakter önizleme ve ilk düzenleyici) | devix-appearance → illenium-appearance → qb-clothing → skinchanger | yok (cinsiyete göre varsayılan model) |

Otomatik seçimi zorlamak için (`server.cfg`):
```cfg
setr devix:framework auto   # qbx | qb | esx
setr devix:inventory auto   # devix | ox | qs | qb | esx
setr devix:notify    auto   # ox | qbx | qb | esx
setr devix:target    auto   # ox | qb
setr devix:progress  auto   # ox | qb
setr devix:textui    auto   # ox | qb | esx
setr devix:keys      auto   # qbx | qb | wasabi | renewed | mrnewb | qs | cd | okok | none
setr devix:fuel      auto   # ox | legacy | cdn | ps | lc | renewed | okok | rcore | native
setr devix:society   auto   # renewed | qb | okok | esx
setr devix:appearance auto  # devix | illenium | qb | esx | none
```

## Performans
- Bridge'in kodu, onu kullanan scriptin **içinde** çalışır (`@devix-bridge/lib.lua`). Çağrılar doğrudan framework'e ya da envantere gider. Bridge resource'una export çağrısı yapılmaz, bu yüzden bridge'in resmon'u artmaz.
- Framework ve sağlayıcılar script açılırken **bir kez** seçilir. Biri sonradan başlar ya da durursa sadece o tür yeniden kurulur.
- Kimlik, ad, meslek, çete ve mesai **statebag'den** okunur, framework'e hiç çağrı yapılmaz.
- Mesaideki kişi sayısı (`GetDutyCount`) `GlobalState`'ten okunur, oyuncular tek tek taranmaz.
- Bridge resource'unun kendisi sadece olay dinler. İçinde döngü yoktur, istemci tarafında hiçbir şey çalıştırmaz.

---

## Script geliştiriciler için

`fxmanifest.lua`:
```lua
dependency 'devix-bridge'
shared_script '@devix-bridge/lib.lua'
```
Script yüklendiğinde global `Bridge` tablosu hazırdır.

### Sunucu
```lua
-- Oyuncu (statebag'den, çağrı maliyeti yok)
Bridge.IsLoggedIn(src)                 --> boolean
Bridge.GetIdentifier(src)              --> citizenid / identifier
Bridge.GetName(src)                    --> 'Ad Soyad'
Bridge.GetJob(src)                     --> { name, label, grade, gradeLabel, duty, boss } | nil
Bridge.GetGang(src)                    --> { name, label, grade, gradeLabel, boss } | nil   (ESX'te yok)
Bridge.HasJob(src, 'police' | {'police','sheriff'}, minGrade?, onDuty?)  --> boolean
Bridge.GetDutyCount('police')          --> number

-- Para: hesap 'cash' | 'bank' | 'crypto' (qb/qbx) | 'black' (esx)
Bridge.GetMoney(src, 'cash')                     --> number
Bridge.AddMoney(src, 'bank', 500, 'sebep')       --> boolean
Bridge.RemoveMoney(src, 'cash', 200, 'sebep')    --> boolean  (bakiye yetmezse false; hiçbir şey düşülmez)
Bridge.SetMoney(src, 'bank', 1000, 'sebep')      --> boolean

-- Meslek / metadata
Bridge.SetJob(src, 'police', 2)        --> boolean
Bridge.GetMetadata(src, 'hunger')
Bridge.SetMetadata(src, 'hunger', 80)  --> boolean

-- Envanter
Bridge.AddItem(src, 'water', 2, metadata?)                --> boolean
Bridge.RemoveItem(src, 'water', 1, metadata?, slot?)      --> boolean
Bridge.GetItemCount(src, 'water', metadata?)              --> number
Bridge.HasItem(src, 'water', 2)                           --> boolean
Bridge.CanCarryItem(src, 'water', 5)                      --> boolean
Bridge.GetItemLabel('water')                              --> 'Su'
Bridge.RegisterUsableItem('water', function(source, item) end)

-- Bildirim: tür 'success' | 'error' | 'info' | 'warning'
Bridge.Notify(src, 'Mesaj', 'success', 5000, 'Başlık?')

-- Araç anahtarı (vehicle = sunucudaki araç varlığı; plaka verilmezse araçtan okunur)
-- qbx_vehiclekeys araç varlığı ister; diğerleri plaka ile de çalışır.
Bridge.GiveKeys(src, vehicle, plate?)     --> boolean
Bridge.RemoveKeys(src, vehicle, plate?)   --> boolean

-- Yakıt (0-100). Export ile çalışan yakıt scriptlerinde değer, aracın sahibi olan istemciye iletilir.
Bridge.SetFuel(vehicle, 100)   --> boolean
Bridge.GetFuel(vehicle)        --> number | nil

-- Meslek kasası (hesap adı = meslek adı, ör. 'mechanic')
Bridge.GetSocietyMoney('mechanic')                  --> number
Bridge.AddSocietyMoney('mechanic', 500, 'sebep?')   --> boolean
Bridge.RemoveSocietyMoney('mechanic', 200, 'sebep?')--> boolean (bakiye yetmezse false)

-- Olaylar
Bridge.On('loaded',   function(src, data) end)
Bridge.On('unloaded', function(src) end)
Bridge.On('job',      function(src, job, oldJob) end)
Bridge.On('gang',     function(src, gang, oldGang) end)
```

### İstemci
```lua
Bridge.IsLoggedIn() · Bridge.GetIdentifier() · Bridge.GetName()
Bridge.GetJob() · Bridge.GetGang() · Bridge.HasJob('police', minGrade?, onDuty?)
Bridge.GetDutyCount('police')

Bridge.On('loaded',   function(data) end)       -- oyuncu zaten yüklüyse hemen çağrılır
Bridge.On('unloaded', function() end)
Bridge.On('job',      function(job, oldJob) end)
Bridge.On('gang',     function(gang, oldGang) end)

Bridge.Notify('Mesaj', 'info', 5000, 'Başlık?')

-- İlerleme çubuğu (ox_lib progressBar biçimi). Tamamlanırsa true, iptal edilirse false döner.
local ok = Bridge.Progress({ duration = 5000, label = 'Tamir ediliyor', canCancel = true,
    disable = { move = true, combat = true }, anim = { dict = 'mini@repair', clip = 'fixing_a_ped' } })

Bridge.ShowTextUI('[E] Aç') ; Bridge.HideTextUI()

Bridge.SetFuel(vehicle, 100) ; Bridge.GetFuel(vehicle)

-- Target (ox_target seçenek biçimi; qb-target'a otomatik çevrilir)
local id = Bridge.AddBoxZone({ coords = vec3(0, 0, 70), size = vec3(2, 2, 2), rotation = 0, options = {
    { name = 'ac', label = 'Aç', icon = 'fa-solid fa-box', distance = 2.0, onSelect = function(data) end },
} })
Bridge.RemoveZone(id)
Bridge.AddLocalEntity(entity, options) ; Bridge.RemoveLocalEntity(entity, names?)
Bridge.AddModel(models, options)       ; Bridge.RemoveModel(models, names?)
```

Seçilen sağlayıcıyı öğrenmek için: `Bridge.framework`, `Bridge.inventory`, `Bridge.notify`, `Bridge.target`, `Bridge.progress`, `Bridge.textui`, `Bridge.keys`, `Bridge.fuel`, `Bridge.society`.

Sunucuda bulunmayan bir sağlayıcının fonksiyonu çağrılırsa (ör. target kurulu değilken `AddBoxZone`) script çökmez. Konsola bir kez uyarı yazılır ve `nil` döner.
