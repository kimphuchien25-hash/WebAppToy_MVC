using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Web;
using System.Web.Mvc;
using WebAppToy.Models;

namespace WebAppToy.Controllers
{
    public class ShoppingCartController : Controller
    {
        private GalacticToy_DbContext dbContext = new GalacticToy_DbContext();
        private string strCart = "Cart";

        // GET: ShoppingCart
        public ActionResult Index()
        {
            return View();
        }

        public ActionResult OrderNow(int? Id)
        {
            if (Id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            Product product = dbContext.Products.Find(Id);
            if (product == null)
            {
                return HttpNotFound();
            }

            if (Session[strCart] == null)
            {
                List<Cart> ListCart = new List<Cart>
                {
                    new Cart(product, 1)
                };
                Session[strCart] = ListCart;
            }
            else
            {
                List<Cart> ListCart = (List<Cart>)Session[strCart];
                int check = IsExistingCheck(Id);
                if (check == -1)
                    ListCart.Add(new Cart(product, 1));
                else
                    ListCart[check].Quantity++;
                Session[strCart] = ListCart;
            }
            return RedirectToAction("Index");
        }

        private int IsExistingCheck(int? Id)
        {
            List<Cart> ListCart = Session[strCart] as List<Cart>;
            if (ListCart == null)
            {
                return -1;
            }
            for (int i = 0; i < ListCart.Count; i++)
            {
                if (ListCart[i].Product.ProId == Id)
                    return i;
            }
            return -1;
        }

        public ActionResult RemoveItem(int? Id)
        {
            if (Id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            List<Cart> ListCart = Session[strCart] as List<Cart>;
            if (ListCart == null)
            {
                return RedirectToAction("Index");
            }
            int check = IsExistingCheck(Id);
            if (check != -1)
            {
                ListCart.RemoveAt(check);
                if (ListCart.Count == 0)
                {
                    Session[strCart] = null;
                }
                else
                {
                    Session[strCart] = ListCart;
                }
            }
            return RedirectToAction("Index");
        }

        [HttpPost]
        public ActionResult UpdateCart(FormCollection field)
        {
            List<Cart> ListCart = Session[strCart] as List<Cart>;
            if (ListCart == null)
            {
                return RedirectToAction("Index");
            }
            string[] quantities = field.GetValues("quantity");
            if (quantities == null)
            {
                return RedirectToAction("Index");
            }
            int count = Math.Min(ListCart.Count, quantities.Length);
            for (int i = 0; i < count; i++)
            {
                int qty;
                if (int.TryParse(quantities[i], out qty))
                {
                    ListCart[i].Quantity = qty;
                }
            }
            ListCart.RemoveAll(c => c.Quantity <= 0);
            Session[strCart] = ListCart.Count == 0 ? null : ListCart;
            return RedirectToAction("Index");
        }

        public ActionResult ClearCart()
        {
            Session[strCart] = null;
            return RedirectToAction("Index");
        }

        public ActionResult CheckOut()
        {
            return View();
        }

        [HttpPost]
        public ActionResult ProcessOrder(FormCollection field)
        {
            List<Cart> ListCart = Session[strCart] as List<Cart>;
            if (ListCart == null || ListCart.Count == 0)
            {
                return RedirectToAction("Index");
            }

            // 1. Save the order into Order table
            var order = new WebAppToy.Models.Order()
            {
                OrderName = "Order_" + DateTime.Now.ToString("yyyyMMddHHmmss"),
                CustomerName = field["cusName"],
                CustomerPhone = field["cusPhone"],
                CustomerEmail = field["cusEmail"],
                CustomerAddress = field["cusAddress"],
                OrderDate = DateTime.Now,
                PaymentType = "Cash",
                Status = "Processing"
            };
            dbContext.Orders.Add(order);
            dbContext.SaveChanges();

            // 2. Save the order detail into OrderDetail table
            foreach (Cart cart in ListCart)
            {
                OrderDetail orderDetail = new OrderDetail()
                {
                    OrderId = order.OrderId,
                    ProductId = cart.Product.ProId,
                    Quantity = Convert.ToInt32(cart.Quantity),
                    Price = cart.Product.ProPrice
                };
                dbContext.OrderDetails.Add(orderDetail);
            }
            dbContext.SaveChanges();

            // 3. Remove shopping cart session
            Session.Remove(strCart);

            return View("OrderSuccess");
        }
    }
}
