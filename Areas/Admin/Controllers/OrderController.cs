using System;
using System.Collections.Generic;
using System.Data.Entity;
using System.Linq;
using System.Net;
using System.Web;
using System.Web.Mvc;
using WebAppToy.Models;

namespace WebAppToy.Areas.Admin.Controllers
{
    public class OrderController : Controller
    {
        private GalacticToy_DbContext db = new GalacticToy_DbContext();
        private static readonly string[] OrderStatuses = { "Processing", "Confirmed", "Shipped", "Completed", "Cancelled" };

        // GET: Admin/Order
        public ActionResult Index(string status)
        {
            var query = db.Orders.Include(o => o.OrderDetails).AsQueryable();
            if (!string.IsNullOrWhiteSpace(status))
            {
                query = query.Where(o => o.Status == status);
                ViewBag.SelectedStatus = status;
            }
            ViewBag.StatusList = new SelectList(OrderStatuses, status);
            return View(query.OrderByDescending(o => o.OrderId).ToList());
        }

        // GET: Admin/Order/Details/5
        public ActionResult Details(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            Order order = db.Orders
                .Include(o => o.OrderDetails.Select(d => d.Product))
                .FirstOrDefault(o => o.OrderId == id);
            if (order == null)
            {
                return HttpNotFound();
            }
            return View(order);
        }

        // GET: Admin/Order/Edit/5
        public ActionResult Edit(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            Order order = db.Orders.Find(id);
            if (order == null)
            {
                return HttpNotFound();
            }
            ViewBag.StatusList = new SelectList(OrderStatuses, order.Status);
            return View(order);
        }

        // POST: Admin/Order/Edit/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Edit(int OrderId, string Status, string PaymentType)
        {
            Order existing = db.Orders.Find(OrderId);
            if (existing == null)
            {
                return HttpNotFound();
            }

            if (!string.IsNullOrWhiteSpace(Status))
            {
                existing.Status = Status.Trim();
            }
            if (!string.IsNullOrWhiteSpace(PaymentType))
            {
                existing.PaymentType = PaymentType.Trim();
            }
            db.SaveChanges();
            TempData["SuccessMessage"] = "Order status updated successfully.";
            return RedirectToAction("Index");
        }

        // GET: Admin/Order/Delete/5
        public ActionResult Delete(int? id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }
            Order order = db.Orders.Include(o => o.OrderDetails).FirstOrDefault(o => o.OrderId == id);
            if (order == null)
            {
                return HttpNotFound();
            }
            return View(order);
        }

        // POST: Admin/Order/Delete/5
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public ActionResult DeleteConfirmed(int id)
        {
            Order order = db.Orders.Include(o => o.OrderDetails).FirstOrDefault(o => o.OrderId == id);
            if (order == null)
            {
                return HttpNotFound();
            }

            if (order.OrderDetails != null && order.OrderDetails.Count > 0)
            {
                db.OrderDetails.RemoveRange(order.OrderDetails);
            }
            db.Orders.Remove(order);
            db.SaveChanges();
            TempData["SuccessMessage"] = "Order deleted successfully.";
            return RedirectToAction("Index");
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
                db.Dispose();
            }
            base.Dispose(disposing);
        }
    }
}
