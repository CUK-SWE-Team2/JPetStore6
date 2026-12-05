/*
 *    Copyright 2010-2026 the original author or authors.
 *
 *    Licensed under the Apache License, Version 2.0 (the "License");
 *    you may not use this file except in compliance with the License.
 *    You may obtain a copy of the License at
 *
 *       https://www.apache.org/licenses/LICENSE-2.0
 *
 *    Unless required by applicable law or agreed to in writing, software
 *    distributed under the License is distributed on an "AS IS" BASIS,
 *    WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 *    See the License for the specific language governing permissions and
 *    limitations under the License.
 */
package org.mybatis.jpetstore;

import static com.codeborne.selenide.Browsers.CHROME;
import static com.codeborne.selenide.CollectionCondition.size;
import static com.codeborne.selenide.Condition.empty;
import static com.codeborne.selenide.Condition.text;
import static com.codeborne.selenide.Condition.value;
import static com.codeborne.selenide.Configuration.baseUrl;
import static com.codeborne.selenide.Configuration.browser;
import static com.codeborne.selenide.Configuration.headless;
import static com.codeborne.selenide.Configuration.timeout;
import static com.codeborne.selenide.Selenide.$;
import static com.codeborne.selenide.Selenide.$$;
import static com.codeborne.selenide.Selenide.open;
import static com.codeborne.selenide.Selenide.title;
import static org.assertj.core.api.Assertions.assertThat;

import com.codeborne.selenide.SelenideElement;
import com.codeborne.selenide.junit5.ScreenShooterExtension;

import java.util.concurrent.TimeUnit;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.openqa.selenium.By;

/**
 * Integration tests for screen transition.
 */
@ExtendWith(ScreenShooterExtension.class)
class ScreenTransitionIT {

  /**
   * Setup selenide.
   */
  @BeforeAll
  static void setupSelenide() {
    browser = CHROME;
    headless = true;
    com.codeborne.selenide.Configuration.browserSize = "1440x900";
    timeout = TimeUnit.SECONDS.toMillis(10);
    baseUrl = System.getProperty("jpetstore.baseUrl", "http://127.0.0.1:8080/jpetstore");
  }

  /**
   * Some tests resize the shared browser window to check the mobile layout. Start every test from the desktop size, or
   * a later test sees the mobile layout (for example the cart icon is hidden) depending on the test order.
   */
  @BeforeEach
  void resetWindowSize() {
    if (com.codeborne.selenide.WebDriverRunner.hasWebDriverStarted()) {
      com.codeborne.selenide.WebDriverRunner.getWebDriver().manage().window()
          .setSize(new org.openqa.selenium.Dimension(1440, 900));
    }
  }

  /**
   * Logout.
   */
  @AfterEach
  void logout() {
    SelenideElement element = $(By.linkText("Sign Out"));
    if (element.exists()) {
      element.click();
    }
  }

  @Test
  void testContextAwareCatalogImages() {
    for (String itemId : new String[] { "EST-1", "EST-4" }) {
      open("/catalog/viewItem?itemId=" + itemId);
      SelenideElement image = $("#Catalog table img");
      assertThat(image.getAttribute("src")).startsWith(baseUrl + "/images/");
      assertThat(Integer.parseInt(image.getDomProperty("naturalWidth"))).isPositive();
    }
    open("/catalog/searchProducts?keyword=fish");
    assertThat($$("#Catalog table img")).isNotEmpty();
    for (SelenideElement image : $$("#Catalog table img")) {
      assertThat(image.getAttribute("src")).startsWith(baseUrl + "/images/");
      assertThat(Integer.parseInt(image.getDomProperty("naturalWidth"))).isPositive();
    }
  }

  @Test
  void testPlainSignupLinkStyles() {
    open("/catalog");
    for (int width : new int[] { 1440, 390 }) {
      com.codeborne.selenide.WebDriverRunner.getWebDriver().manage().window()
          .setSize(new org.openqa.selenium.Dimension(width, 900));
      SelenideElement signup = $(By.linkText("Sign Up"));
      SelenideElement signin = $(By.linkText("Sign In"));
      SelenideElement cart = $("#MenuContent a[href$='/cart']");
      for (String property : new String[] { "color", "font-size", "font-weight", "padding", "background-color",
          "border-top-width", "border-radius" }) {
        assertThat(signup.getCssValue(property)).isEqualTo(signin.getCssValue(property))
            .isEqualTo(cart.getCssValue(property));
      }
      assertThat(org.openqa.selenium.support.Color
          .fromString($("#Search input[type='submit']").getCssValue("background-color")).asHex()).isEqualTo("#246247");
      com.codeborne.selenide.Selenide.screenshot("signup-links-" + width);
    }
    $(By.linkText("Sign Up")).click();
    assertThat(com.codeborne.selenide.WebDriverRunner.url()).endsWith("/account/new");
  }

  @Test
  void testHeroCategoryModalNavigation() {
    String[][] categories = { { "FISH", "Fish" }, { "DOGS", "Dogs" }, { "CATS", "Cats" }, { "REPTILES", "Reptiles" },
        { "BIRDS", "Birds" } };
    for (String[] category : categories) {
      open("/catalog");
      $("#categoryDialog").shouldNotBe(com.codeborne.selenide.Condition.visible);
      $("#openCategoryDialog").click();
      $("#categoryDialog").shouldBe(com.codeborne.selenide.Condition.visible);
      $$("#categoryDialog nav a").shouldHave(size(5));
      $("#categoryDialog a[href$='categoryId=" + category[0] + "']").click();
      $("#Catalog h2").shouldHave(text(category[1]));
      assertThat(com.codeborne.selenide.WebDriverRunner.url())
          .endsWith("/catalog/viewCategory?categoryId=" + category[0]);
      assertThat($$("#Catalog table td a").size()).isGreaterThan(0);
    }
  }

  @Test
  void testHeroCategoryModalKeyboardAndMobile() {
    open("/catalog");
    $("#openCategoryDialog").sendKeys(org.openqa.selenium.Keys.ENTER);
    $("#closeCategoryDialog").shouldBe(com.codeborne.selenide.Condition.focused);
    $("#closeCategoryDialog")
        .sendKeys(org.openqa.selenium.Keys.chord(org.openqa.selenium.Keys.SHIFT, org.openqa.selenium.Keys.TAB));
    $("#categoryDialog a[href$='categoryId=BIRDS']").shouldBe(com.codeborne.selenide.Condition.focused)
        .sendKeys(org.openqa.selenium.Keys.TAB);
    $("#closeCategoryDialog").shouldBe(com.codeborne.selenide.Condition.focused)
        .sendKeys(org.openqa.selenium.Keys.ESCAPE);
    $("#categoryDialog").shouldNotBe(com.codeborne.selenide.Condition.visible);
    $("#openCategoryDialog").shouldBe(com.codeborne.selenide.Condition.focused);
    $("#openCategoryDialog").click();
    $("#closeCategoryDialog").click();
    $("#categoryDialog").shouldNotBe(com.codeborne.selenide.Condition.visible);
    $("#openCategoryDialog").shouldBe(com.codeborne.selenide.Condition.focused);
    org.openqa.selenium.chromium.HasCdp cdp = (org.openqa.selenium.chromium.HasCdp) com.codeborne.selenide.WebDriverRunner
        .getWebDriver();
    try {
      cdp.executeCdpCommand("Emulation.setDeviceMetricsOverride",
          java.util.Map.of("width", 390, "height", 844, "deviceScaleFactor", 1, "mobile", true));
      $("#openCategoryDialog").click();
      $("#categoryDialog").shouldBe(com.codeborne.selenide.Condition.visible);
      Boolean fits = com.codeborne.selenide.Selenide
          .executeJavaScript("const d = document.getElementById('categoryDialog'); const r = d.getBoundingClientRect();"
              + "return innerWidth === 390 && r.left >= 0 && r.right <= innerWidth"
              + " && r.top >= 0 && r.bottom <= innerHeight && d.scrollWidth <= d.clientWidth;");
      assertThat(fits).isTrue();
      com.codeborne.selenide.Selenide.screenshot("category-modal-mobile");
      $("#categoryDialog a[href$='categoryId=CATS']").click();
      $("#Catalog h2").shouldHave(text("Cats"));
    } finally {
      cdp.executeCdpCommand("Emulation.clearDeviceMetricsOverride", java.util.Map.of());
    }
  }

  /**
   * Test order.
   */
  @Test
  void testOrder() {

    // Open the home page
    open("/");
    assertThat(title()).isEqualTo("JPetStore Demo");
    $(By.cssSelector("#Content h2")).shouldBe(text("Welcome to JPetStore 6"));

    // Move to the top page
    $(By.linkText("Enter the Store")).click();
    $(By.id("WelcomeContent")).shouldBe(empty);

    // Move to sign in page & sign
    $(By.linkText("Sign In")).click();
    $(By.name("username")).setValue("j2ee");
    $(By.name("password")).setValue("j2ee");
    $(By.name("signon")).click();
    $(By.id("WelcomeContent")).shouldBe(text("Welcome ABC!"));

    // Search items
    $(By.name("keyword")).setValue("fish");
    $(By.name("searchProducts")).click();
    $$(By.cssSelector("#Catalog table tr")).shouldHave(size(4));

    // Select item
    $(By.linkText("Fresh Water fish from China")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Goldfish"));

    // Add a item to the cart
    $(By.linkText("Add to Cart")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Shopping Cart"));

    // Add a item to the cart
    $(By.cssSelector("#QuickLinks a[href$='categoryId=BIRDS']")).click();
    $(By.linkText("AV-CB-01")).click();
    $(By.linkText("EST-18")).click();
    $(By.linkText("Add to Cart")).click();
    $(By.cssSelector("#Cart tr:nth-of-type(4) td")).shouldBe(text("Sub Total: $199.00"));

    // Update quantity
    $(By.name("EST-20")).setValue("10");
    $(By.name("updateCartQuantities")).click();
    $(By.cssSelector("#Catalog tr td:nth-of-type(7)")).shouldBe(text("$55.00"));
    $(By.cssSelector("#Cart tr:nth-of-type(4) td")).shouldBe(text("Sub Total: $248.50"));

    // Remove item
    $(By.cssSelector("#Cart tr:nth-of-type(3) td:nth-of-type(8) a")).click();
    $(By.cssSelector("#Cart tr:nth-of-type(3) td")).shouldBe(text("Sub Total: $55.00"));

    // Checkout cart items
    $(By.linkText("Proceed to Checkout")).click();
    assertThat(title()).isEqualTo("JPetStore Demo");

    // Changing shipping address
    $(By.name("shippingAddressRequired")).click();
    $(By.name("newOrder")).click();
    $(By.cssSelector("#Catalog tr th")).shouldBe(text("Shipping Address"));
    $(By.name("shipAddress2")).setValue("MS UCUP02-207");

    // Confirm order information
    $(By.name("newOrder")).click();
    $(By.cssSelector("#Catalog")).shouldBe(text("Please confirm the information below and then press continue..."));

    // Submit order
    $(By.id("responsibilityTitle")).shouldHave(text("반려동물은 평생 함께할 가족입니다."));
    $(By.cssSelector("input.Button[value='Confirm']")).shouldBe(com.codeborne.selenide.Condition.disabled);
    $(By.id("responsibilityAccepted")).sendKeys(org.openqa.selenium.Keys.SPACE);
    $(By.id("responsibilityAccepted")).shouldBe(com.codeborne.selenide.Condition.selected);
    $(By.cssSelector("input.Button[value='Confirm']")).click();
    $(By.cssSelector("#Catalog")).shouldHave(text("Order #"));
    String orderId = extractOrderId($(By.cssSelector("#Catalog table tr")).text());

    // Show profile page
    $(By.linkText("My Account")).click();
    $(By.cssSelector("#Catalog h3")).shouldBe(text("User Information"));

    // Show orders
    $(By.linkText("My Orders")).click();
    $(By.cssSelector("#Content h2")).shouldBe(text("My Orders"));

    // Show order detail
    $(By.linkText(orderId)).click();
    assertThat(extractOrderId($(By.cssSelector("#Catalog table tr")).text())).isEqualTo(orderId);

    // Refresh the GET receipt: the same order must still be displayed.
    com.codeborne.selenide.Selenide.refresh();
    assertThat(extractOrderId($(By.cssSelector("#Catalog table tr")).text())).isEqualTo(orderId);

    // Purchased-product review: Korean input and HTML are rendered as text.
    open("/catalog/viewProduct?productId=FI-FW-02");
    $("#reviewRating").selectOptionByValue("5");
    $("#reviewContent").setValue("책임 있게 함께해요 <script>window.reviewInjected=true</script>");
    $("#reviewForm button[type='submit']").click();
    $(".messages").shouldHave(text("리뷰가 저장되었습니다."));
    $("#ReviewSection").shouldHave(text("책임 있게 함께해요 <script>"));
    assertThat((Object) com.codeborne.selenide.Selenide.executeJavaScript("return window.reviewInjected")).isNull();
    $("#reviewRating").selectOptionByValue("4");
    $("#reviewContent").setValue("한글 리뷰 수정 확인");
    $("#reviewForm button[type='submit']").click();
    $(".messages").shouldHave(text("리뷰가 저장되었습니다."));
    $("#reviewContent").shouldHave(value("한글 리뷰 수정 확인"));
    $("form[action$='/review/delete'] button").click();
    com.codeborne.selenide.Selenide.confirm();
    $(".messages").shouldHave(text("리뷰가 삭제되었습니다."));

    // Sign out
    $(By.linkText("Sign Out")).click();
    $(By.id("WelcomeContent")).shouldBe(empty);

  }

  @Test
  void testCancelPurchaseAndRecommendationIntake() {
    open("/account");
    $(By.name("username")).setValue("j2ee");
    $(By.name("password")).setValue("j2ee");
    $(By.name("signon")).click();
    $(By.linkText("Sign Out")).shouldHave(text("Sign Out"));
    open("/order/list");
    $("#Content table").shouldHave(text("Order ID"));
    int ordersBefore = $$("#Content table tr").size();
    open("/cart/addItem?workingItemId=EST-1");
    $(By.linkText("Proceed to Checkout")).click();
    $(By.name("newOrder")).click();
    $("#responsibilityTitle").shouldHave(text("반려동물은 평생 함께할 가족입니다."));
    // Cancellation must work with the required acknowledgement unchecked.
    $("#purchaseConfirmation button[formnovalidate]").click();
    $("#Cart").shouldHave(text("EST-1"));
    open("/order/list");
    $("#Content table").shouldHave(text("Order ID"));
    $$("#Content table tr").shouldHave(size(ordersBefore));
    open("/catalog");
    $("#RecommendationEntry a").shouldHave(com.codeborne.selenide.Condition.href(baseUrl + "/recommendation")).click();
    $("#currentPets").setValue("금붕어 1마리");
    $("input[name='categoryId'][value='CATS']").click();
    $("#Recommendation button[type='submit']").click();
    $("#Recommendation").shouldHave(text("사전 답변을 받았어요"), text("금붕어 1마리"));
    $("form[action$='/recommendation/chat/start'] button").shouldBe(com.codeborne.selenide.Condition.enabled);
  }

  @Test
  void testResponsiveScreens() {
    open("/catalog");
    org.openqa.selenium.WebDriver driver = com.codeborne.selenide.WebDriverRunner.getWebDriver();
    try {
      for (int width : new int[] { 1440, 390 }) {
        driver.manage().window().setSize(new org.openqa.selenium.Dimension(width, 900));
        ((org.openqa.selenium.chromium.HasCdp) driver).executeCdpCommand("Emulation.setDeviceMetricsOverride",
            java.util.Map.of("width", width, "height", 900, "deviceScaleFactor", 1, "mobile", width < 600));
        for (String path : new String[] { "/catalog", "/catalog/viewCategory?categoryId=CATS",
            "/catalog/viewProduct?productId=FL-DLH-02", "/cart", "/account", "/account/new" }) {
          open(path);
          $("#Content").shouldBe(com.codeborne.selenide.Condition.visible);
          if (path.contains("FL-DLH-02")) {
            $(".pet-detail").shouldHave(text("동물 상세정보"));
            $(".pet-detail__references").shouldBe(com.codeborne.selenide.Condition.visible);
          }
          Number overflow = com.codeborne.selenide.Selenide
              .executeJavaScript("return document.documentElement.scrollWidth - window.innerWidth");
          Number viewport = com.codeborne.selenide.Selenide.executeJavaScript("return window.innerWidth");
          assertThat(viewport.intValue()).isEqualTo(width);
          assertThat(overflow.intValue()).as("horizontal overflow at %s, width %s", path, width).isLessThanOrEqualTo(1);
          com.codeborne.selenide.Selenide.screenshot("ui-" + width + "-" + path.replaceAll("[^a-zA-Z0-9]", "-"));
        }
      }
    } finally {
      ((org.openqa.selenium.chromium.HasCdp) driver).executeCdpCommand("Emulation.clearDeviceMetricsOverride",
          java.util.Map.of());
      driver.manage().window().setSize(new org.openqa.selenium.Dimension(1366, 900));
    }
  }

  /**
   * Test update profile.
   */
  @Test
  void testUpdateProfile() {
    // Open the home page
    open("/");
    assertThat(title()).isEqualTo("JPetStore Demo");

    // Move to the top page
    $(By.linkText("Enter the Store")).click();
    $(By.id("WelcomeContent")).shouldBe(empty);

    // Move to sign in page & sign
    $(By.linkText("Sign In")).click();
    $(By.name("username")).setValue("j2ee");
    $(By.name("password")).setValue("j2ee");
    $(By.name("signon")).click();
    $(By.id("WelcomeContent")).shouldBe(text("Welcome ABC!"));

    // Show profile page
    $(By.linkText("My Account")).click();
    $(By.cssSelector("#Catalog h3")).shouldBe(text("User Information"));
    $$(By.cssSelector("#Catalog table td")).get(1).shouldBe(text("j2ee"));

    // Edit account
    $(By.name("phone")).setValue("555-555-5556");
    $(By.name("editAccount")).click();
    $(By.cssSelector("#Catalog h3")).shouldBe(text("User Information"));
    $$(By.cssSelector("#Catalog table td")).get(1).shouldBe(text("j2ee"));
    $(By.name("phone")).shouldBe(value("555-555-5556"));
  }

  /**
   * Test registration user.
   */
  @Test
  void testRegistrationUser() {
    // Open the home page
    open("/");
    assertThat(title()).isEqualTo("JPetStore Demo");

    // Move to the top page
    $(By.linkText("Enter the Store")).click();
    $(By.id("WelcomeContent")).shouldBe(empty);

    // Move to sign in page & sign
    $(By.linkText("Sign In")).click();
    $(By.cssSelector("#Catalog p")).shouldBe(text("Please enter your username and password."));

    // Move to use registration page
    $(By.linkText("Register Now!")).click();
    $(By.cssSelector("#Catalog h3")).shouldBe(text("User Information"));

    // Create a new user
    String userId = String.valueOf(System.currentTimeMillis());
    $(By.name("username")).setValue(userId);
    $(By.name("password")).setValue("password");
    $(By.name("repeatedPassword")).setValue("password");
    $(By.name("firstName")).setValue("지민");
    $(By.name("lastName")).setValue("MyBatis");
    $(By.name("email")).setValue("jon.mybatis@test.com");
    $(By.name("phone")).setValue("09012345678");
    $(By.name("address1")).setValue("Address1");
    $(By.name("address2")).setValue("Address2");
    $(By.name("city")).setValue("Minato-Ku");
    $(By.name("state")).setValue("Tokyo");
    $(By.name("zip")).setValue("0001234");
    $(By.name("country")).setValue("Japan");
    $(By.name("languagePreference")).selectOption("japanese");
    $(By.name("favouriteCategoryId")).selectOption("CATS");
    $(By.name("listOption")).setSelected(true);
    $(By.name("bannerOption")).setSelected(true);
    $(By.name("newAccount")).click();
    $(By.id("WelcomeContent")).shouldBe(empty);

    // Move to sign in page & sign
    $(By.linkText("Sign In")).click();
    $(By.name("username")).setValue(userId);
    $(By.name("password")).setValue("password");
    $(By.name("signon")).click();
    $(By.id("WelcomeContent")).shouldBe(text("Welcome 지민!"));

  }

  /**
   * Test select items.
   */
  @Test
  void testSelectItems() {
    // Open the home page
    open("/");
    assertThat(title()).isEqualTo("JPetStore Demo");

    // Move to the top page
    $(By.linkText("Enter the Store")).click();
    $(By.id("WelcomeContent")).shouldBe(empty);

    // Move to category
    $(By.cssSelector("#SidebarContent a")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Fish"));

    // Move to items
    $(By.linkText("FI-SW-01")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Angelfish"));

    // Move to item detail
    $(By.linkText("EST-1")).click();
    $$(By.cssSelector("#Catalog table tr td")).get(2).shouldBe(text("Large Angelfish"));

    // Back to items
    $(By.linkText("Return to FI-SW-01")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Angelfish"));

    // Back to category
    $(By.linkText("Return to FISH")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Fish"));

    // Back to the top page
    $(By.linkText("Return to Main Menu")).click();
    $(By.id("WelcomeContent")).shouldBe(empty);

  }

  /**
   * Test view cart.
   */
  @Test
  void testViewCart() {

    // Open the home page
    open("/");
    assertThat(title()).isEqualTo("JPetStore Demo");

    // Move to the top page
    $(By.linkText("Enter the Store")).click();
    $(By.id("WelcomeContent")).shouldBe(empty);

    // Move to cart
    $(By.name("img_cart")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Shopping Cart"));

  }

  /**
   * Test view help.
   */
  @Test
  void testViewHelp() {

    // Open the home page
    open("/");
    assertThat(title()).isEqualTo("JPetStore Demo");

    // Move to the top page
    $(By.linkText("Enter the Store")).click();
    $(By.id("WelcomeContent")).shouldBe(empty);

    // Move to help
    $(By.linkText("?")).click();
    $(By.cssSelector("#Content h1")).shouldBe(text("JPetStore Demo"));

  }

  /**
   * Test sidebar content on top page.
   */
  @Test
  void testSidebarContentOnTopPage() {
    // Open the home page
    open("/");
    assertThat(title()).isEqualTo("JPetStore Demo");

    // Move to the top page
    $(By.linkText("Enter the Store")).click();
    $(By.id("WelcomeContent")).shouldBe(empty);

    // Move to Fish category
    $(By.cssSelector("#SidebarContent a:nth-of-type(1)")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Fish"));
    $(By.linkText("Return to Main Menu")).click();

    // Move to Dogs category
    $(By.cssSelector("#SidebarContent a:nth-of-type(2)")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Dogs"));
    $(By.linkText("Return to Main Menu")).click();

    // Move to Cats category
    $(By.cssSelector("#SidebarContent a:nth-of-type(3)")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Cats"));
    $(By.linkText("Return to Main Menu")).click();

    // Move to Reptiles category
    $(By.cssSelector("#SidebarContent a:nth-of-type(4)")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Reptiles"));
    $(By.linkText("Return to Main Menu")).click();

    // Move to Birds category
    $(By.cssSelector("#SidebarContent a:nth-of-type(5)")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Birds"));
    $(By.linkText("Return to Main Menu")).click();
  }

  /**
   * Test quick links.
   */
  @Test
  void testQuickLinks() {
    // Open the home page
    open("/");
    assertThat(title()).isEqualTo("JPetStore Demo");

    // Move to the top page
    $(By.linkText("Enter the Store")).click();
    $(By.id("WelcomeContent")).shouldBe(empty);

    $("#QuickLinks a[href$='/catalog/viewAllItems']").click();
    $("#Catalog h2").shouldHave(text("All Products"));
    $("#Catalog a[href$='itemId=EST-18']").shouldHave(text("EST-18"));

    // Move to Fish category
    $(By.cssSelector("#QuickLinks a[href$='categoryId=FISH']")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Fish"));

    // Move to Dogs category
    $(By.cssSelector("#QuickLinks a[href$='categoryId=DOGS']")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Dogs"));

    // Move to Reptiles category
    $(By.cssSelector("#QuickLinks a[href$='categoryId=REPTILES']")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Reptiles"));

    // Move to Cats category
    $(By.cssSelector("#QuickLinks a[href$='categoryId=CATS']")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Cats"));

    // Move to Birds category
    $(By.cssSelector("#QuickLinks a[href$='categoryId=BIRDS']")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Birds"));
  }

  /**
   * Test main image content on top page.
   */
  @Test
  void testMainImageContentOnTopPage() {
    // Open the home page
    open("/");
    assertThat(title()).isEqualTo("JPetStore Demo");

    // Move to the top page
    $(By.linkText("Enter the Store")).click();
    $(By.id("WelcomeContent")).shouldBe(empty);

    // Move to Birds category
    $(By.cssSelector("#MainImageContent area:nth-of-type(1)")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Birds"));
    $(By.linkText("Return to Main Menu")).click();

    // Move to Fish category
    $(By.cssSelector("#MainImageContent area:nth-of-type(2)")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Fish"));
    $(By.linkText("Return to Main Menu")).click();

    // Move to Dogs category
    $(By.cssSelector("#MainImageContent area:nth-of-type(3)")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Dogs"));
    $(By.linkText("Return to Main Menu")).click();

    // Move to Reptiles category
    $(By.cssSelector("#MainImageContent area:nth-of-type(4)")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Reptiles"));
    $(By.linkText("Return to Main Menu")).click();

    // Move to Cats category
    $(By.cssSelector("#MainImageContent area:nth-of-type(5)")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Cats"));
    $(By.linkText("Return to Main Menu")).click();

    // Move to Birds category
    $(By.cssSelector("#MainImageContent area:nth-of-type(6)")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Birds"));
    $(By.linkText("Return to Main Menu")).click();
  }

  /**
   * Test logo content.
   */
  @Test
  void testLogoContent() {
    // Open the home page
    open("/");
    assertThat(title()).isEqualTo("JPetStore Demo");

    // Move to the top page
    $(By.linkText("Enter the Store")).click();
    $(By.id("WelcomeContent")).shouldBe(empty);

    // Move to Birds category
    $(By.cssSelector("#MainImageContent area:nth-of-type(1)")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Birds"));

    // Move to top by clicking logo
    $(By.cssSelector("#LogoContent a")).click();

    // Move to Cats category
    $(By.cssSelector("#MainImageContent area:nth-of-type(5)")).click();
    $(By.cssSelector("#Catalog h2")).shouldBe(text("Cats"));
  }

  /**
   * Extract order id.
   *
   * @param target
   *          the target
   *
   * @return the string
   */
  private static String extractOrderId(String target) {
    Matcher matcher = Pattern.compile("Order #(\\d{4}) .*").matcher(target);
    String orderId = "";
    if (matcher.find()) {
      orderId = matcher.group(1);
    }
    return orderId;
  }

}
